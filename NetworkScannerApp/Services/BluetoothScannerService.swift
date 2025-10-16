//
//  BluetoothScannerService.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import Foundation
import CoreBluetooth
import Combine

class BluetoothScannerService: NSObject, ObservableObject {
    @Published var discoveredDevices: [DeviceModel] = []
    @Published var isScanning = false
    @Published var bluetoothState: CBManagerState = .unknown
    @Published var errorMessage: String?
    
    private var centralManager: CBCentralManager?
    private var discoveredPeripherals: [UUID: CBPeripheral] = [:]
    private var scanTimer: Timer?
    private let scanDuration: TimeInterval = 15.0
    
    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }
    
    func startScanning() {
        guard let centralManager = centralManager else { return }
        
        guard centralManager.state == .poweredOn else {
            errorMessage = "Bluetooth выключен или недоступен"
            return
        }
        
        discoveredDevices.removeAll()
        discoveredPeripherals.removeAll()
        isScanning = true
        errorMessage = nil
        
        centralManager.scanForPeripherals(withServices: nil, options: [
            CBCentralManagerScanOptionAllowDuplicatesKey: false
        ])
        
        // Автоматическая остановка через 15 секунд
        scanTimer?.invalidate()
        scanTimer = Timer.scheduledTimer(withTimeInterval: scanDuration, repeats: false) { [weak self] _ in
            self?.stopScanning()
        }
    }
    
    func stopScanning() {
        centralManager?.stopScan()
        isScanning = false
        scanTimer?.invalidate()
        scanTimer = nil
    }
    
    func connect(to device: DeviceModel) {
        guard let peripheral = discoveredPeripherals[device.id] else { return }
        
        if let index = discoveredDevices.firstIndex(where: { $0.id == device.id }) {
            discoveredDevices[index].status = .connecting
        }
        
        centralManager?.connect(peripheral, options: nil)
    }
    
    func disconnect(from device: DeviceModel) {
        guard let peripheral = discoveredPeripherals[device.id] else { return }
        centralManager?.cancelPeripheralConnection(peripheral)
    }
}

// MARK: - CBCentralManagerDelegate

extension BluetoothScannerService: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        bluetoothState = central.state
        
        switch central.state {
        case .poweredOn:
            errorMessage = nil
        case .poweredOff:
            errorMessage = "Bluetooth выключен. Пожалуйста, включите его в настройках."
            stopScanning()
        case .unauthorized:
            errorMessage = "Доступ к Bluetooth запрещен. Проверьте разрешения в настройках."
            stopScanning()
        case .unsupported:
            errorMessage = "Bluetooth не поддерживается на этом устройстве."
            stopScanning()
        default:
            errorMessage = "Статус Bluetooth неизвестен."
        }
    }
    
    func centralManager(_ central: CBCentralManager, 
                       didDiscover peripheral: CBPeripheral,
                       advertisementData: [String: Any],
                       rssi RSSI: NSNumber) {
        
        guard RSSI.intValue != 127 else { return } // Фильтрация недопустимых значений RSSI
        
        let deviceName = peripheral.name ?? "Неизвестное устройство"
        let device = DeviceModel(
            id: peripheral.identifier,
            name: deviceName,
            deviceType: .bluetooth,
            status: .discovered,
            uuid: peripheral.identifier.uuidString,
            rssi: RSSI.intValue
        )
        
        discoveredPeripherals[peripheral.identifier] = peripheral
        
        if let index = discoveredDevices.firstIndex(where: { $0.id == peripheral.identifier }) {
            discoveredDevices[index] = device
        } else {
            discoveredDevices.append(device)
        }
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        if let index = discoveredDevices.firstIndex(where: { $0.id == peripheral.identifier }) {
            discoveredDevices[index].status = .connected
        }
    }
    
    func centralManager(_ central: CBCentralManager, 
                       didFailToConnect peripheral: CBPeripheral,
                       error: Error?) {
        if let index = discoveredDevices.firstIndex(where: { $0.id == peripheral.identifier }) {
            discoveredDevices[index].status = .disconnected
        }
        errorMessage = "Не удалось подключиться: \(error?.localizedDescription ?? "Неизвестная ошибка")"
    }
    
    func centralManager(_ central: CBCentralManager, 
                       didDisconnectPeripheral peripheral: CBPeripheral,
                       error: Error?) {
        if let index = discoveredDevices.firstIndex(where: { $0.id == peripheral.identifier }) {
            discoveredDevices[index].status = .disconnected
        }
    }
}

