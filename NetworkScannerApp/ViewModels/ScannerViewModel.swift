//
//  ScannerViewModel.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import Foundation
import Combine

class ScannerViewModel: ObservableObject {
    @Published var allDevices: [DeviceModel] = []
    @Published var filteredDevices: [DeviceModel] = []
    @Published var isScanning = false
    @Published var errorMessage: String?
    @Published var scanProgress: Double = 0.0
    @Published var searchText: String = ""
    @Published var selectedFilter: DeviceTypeFilter = .all
    @Published var showAlert = false
    @Published var alertMessage = ""
    @Published var currentScanSession: ScanSession?
    
    private let bluetoothService: BluetoothScannerService
    private let lanService: LANScannerService
    private let persistenceController: PersistenceController
    private var cancellables = Set<AnyCancellable>()
    
    enum DeviceTypeFilter: String, CaseIterable {
        case all = "Все"
        case bluetooth = "Bluetooth"
        case lan = "LAN"
    }
    
    init(bluetoothService: BluetoothScannerService = BluetoothScannerService(),
         lanService: LANScannerService = LANScannerService(),
         persistenceController: PersistenceController = .shared) {
        self.bluetoothService = bluetoothService
        self.lanService = lanService
        self.persistenceController = persistenceController
        
        setupBindings()
    }
    
    private func setupBindings() {
        // Bluetooth устройства
        bluetoothService.$discoveredDevices
            .sink { [weak self] devices in
                self?.updateDevices()
            }
            .store(in: &cancellables)
        
        bluetoothService.$isScanning
            .sink { [weak self] scanning in
                self?.updateScanningState()
            }
            .store(in: &cancellables)
        
        bluetoothService.$errorMessage
            .sink { [weak self] error in
                if let error = error {
                    self?.showError(error)
                }
            }
            .store(in: &cancellables)
        
        // LAN устройства
        lanService.$discoveredDevices
            .sink { [weak self] devices in
                self?.updateDevices()
            }
            .store(in: &cancellables)
        
        lanService.$isScanning
            .sink { [weak self] scanning in
                self?.updateScanningState()
            }
            .store(in: &cancellables)
        
        lanService.$errorMessage
            .sink { [weak self] error in
                if let error = error {
                    self?.showError(error)
                }
            }
            .store(in: &cancellables)
        
        lanService.$progress
            .sink { [weak self] progress in
                self?.scanProgress = progress
            }
            .store(in: &cancellables)
        
        // Поиск и фильтрация
        $searchText
            .combineLatest($selectedFilter, $allDevices)
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] searchText, filter, devices in
                self?.applyFilters(searchText: searchText, filter: filter, devices: devices)
            }
            .store(in: &cancellables)
    }
    
    func startScanning(type: ScanSession.ScanType = .both) {
        // Создаем новую сессию сканирования
        currentScanSession = ScanSession(scanType: type)
        
        allDevices.removeAll()
        errorMessage = nil
        scanProgress = 0.0
        
        switch type {
        case .bluetooth:
            bluetoothService.startScanning()
        case .lan:
            lanService.startScanning()
        case .both:
            bluetoothService.startScanning()
            lanService.startScanning()
        }
    }
    
    func stopScanning() {
        bluetoothService.stopScanning()
        lanService.stopScanning()
        
        // Завершаем сессию сканирования
        if var session = currentScanSession {
            session.endDate = Date()
            session.devicesFound = allDevices.count
            persistenceController.saveScanSession(session)
            currentScanSession = nil
        }
        
        // Сохраняем найденные устройства
        saveDiscoveredDevices()
        
        // Показываем сообщение о завершении
        alertMessage = "Сканирование завершено! Найдено устройств: \(allDevices.count)"
        showAlert = true
    }
    
    private func updateDevices() {
        var combined = bluetoothService.discoveredDevices
        combined.append(contentsOf: lanService.discoveredDevices)
        allDevices = combined
        applyFilters(searchText: searchText, filter: selectedFilter, devices: combined)
    }
    
    private func updateScanningState() {
        isScanning = bluetoothService.isScanning || lanService.isScanning
    }
    
    private func applyFilters(searchText: String, filter: DeviceTypeFilter, devices: [DeviceModel]) {
        var result = devices
        
        // Фильтр по типу
        if filter != .all {
            result = result.filter { device in
                switch filter {
                case .bluetooth:
                    return device.deviceType == .bluetooth
                case .lan:
                    return device.deviceType == .lan
                case .all:
                    return true
                }
            }
        }
        
        // Фильтр по поиску
        if !searchText.isEmpty {
            result = result.filter { device in
                device.name.localizedCaseInsensitiveContains(searchText) ||
                device.ipAddress?.localizedCaseInsensitiveContains(searchText) == true ||
                device.macAddress?.localizedCaseInsensitiveContains(searchText) == true
            }
        }
        
        filteredDevices = result
    }
    
    private func saveDiscoveredDevices() {
        allDevices.forEach { device in
            persistenceController.saveDevice(device)
        }
    }
    
    private func showError(_ message: String) {
        errorMessage = message
        alertMessage = message
        showAlert = true
    }
    
    func connectToDevice(_ device: DeviceModel) {
        if device.deviceType == .bluetooth {
            bluetoothService.connect(to: device)
        }
    }
    
    func disconnectFromDevice(_ device: DeviceModel) {
        if device.deviceType == .bluetooth {
            bluetoothService.disconnect(from: device)
        }
    }
}

