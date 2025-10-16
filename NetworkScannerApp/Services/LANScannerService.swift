//
//  LANScannerService.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import Foundation
import Network
import Combine

class LANScannerService: ObservableObject {
    @Published var discoveredDevices: [DeviceModel] = []
    @Published var isScanning = false
    @Published var errorMessage: String?
    @Published var progress: Double = 0.0
    
    private var scanTimer: Timer?
    private let scanDuration: TimeInterval = 15.0
    private var activeConnections: [NWConnection] = []
    
    func startScanning() {
        guard !isScanning else { return }
        
        isScanning = true
        discoveredDevices.removeAll()
        errorMessage = nil
        progress = 0.0
        
        // Получаем локальный IP адрес
        guard let localIP = getLocalIPAddress() else {
            errorMessage = "Не удалось определить локальный IP адрес"
            isScanning = false
            return
        }
        
        // Извлекаем подсеть (например, 192.168.1)
        let subnet = extractSubnet(from: localIP)
        
        // Сканируем диапазон IP адресов
        scanSubnet(subnet)
        
        // Автоматическая остановка через 15 секунд
        scanTimer?.invalidate()
        scanTimer = Timer.scheduledTimer(withTimeInterval: scanDuration, repeats: false) { [weak self] _ in
            self?.stopScanning()
        }
    }
    
    func stopScanning() {
        isScanning = false
        scanTimer?.invalidate()
        scanTimer = nil
        
        // Отменяем все активные соединения
        activeConnections.forEach { $0.cancel() }
        activeConnections.removeAll()
    }
    
    private func scanSubnet(_ subnet: String) {
        let dispatchGroup = DispatchGroup()
        let queue = DispatchQueue(label: "com.networkscanner.lan", attributes: .concurrent)
        
        // Сканируем диапазон от 1 до 254
        for i in 1...254 {
            let ipAddress = "\(subnet).\(i)"
            
            dispatchGroup.enter()
            queue.async { [weak self] in
                self?.pingHost(ipAddress) { isReachable, hostName in
                    if isReachable {
                        DispatchQueue.main.async {
                            let device = DeviceModel(
                                name: hostName ?? "Устройство \(i)",
                                deviceType: .lan,
                                status: .discovered,
                                ipAddress: ipAddress
                            )
                            self?.discoveredDevices.append(device)
                        }
                    }
                    
                    DispatchQueue.main.async {
                        self?.progress = Double(i) / 254.0
                    }
                    
                    dispatchGroup.leave()
                }
            }
        }
    }
    
    private func pingHost(_ host: String, completion: @escaping (Bool, String?) -> Void) {
        guard let port = NWEndpoint.Port(rawValue: 80) else {
            completion(false, nil)
            return
        }
        
        let connection = NWConnection(
            host: NWEndpoint.Host(host),
            port: port,
            using: .tcp
        )
        
        activeConnections.append(connection)
        
        connection.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                // Пытаемся получить имя хоста
                self?.resolveHostName(for: host) { hostName in
                    completion(true, hostName)
                }
                connection.cancel()
                
            case .failed, .waiting:
                completion(false, nil)
                connection.cancel()
                
            default:
                break
            }
        }
        
        connection.start(queue: .global())
        
        // Таймаут для проверки
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) {
            if connection.state != .ready {
                connection.cancel()
                completion(false, nil)
            }
        }
    }
    
    private func resolveHostName(for ipAddress: String, completion: @escaping (String?) -> Void) {
        let host = ipAddress as CFString
        var hostRef: Unmanaged<CFHost>? = CFHostCreateWithName(nil, host).map(Unmanaged.passRetained)
        
        guard let hostObject = hostRef?.takeRetainedValue() else {
            completion(nil)
            return
        }
        
        CFHostStartInfoResolution(hostObject, .names, nil)
        
        var success: DarwinBoolean = false
        if let names = CFHostGetNames(hostObject, &success)?.takeUnretainedValue() as? [String],
           success.boolValue,
           let firstAddress = names.first {
            completion(firstAddress)
        } else {
            completion(nil)
        }
    }
    
    private func getLocalIPAddress() -> String? {
        var address: String?
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        
        guard getifaddrs(&ifaddr) == 0 else { return nil }
        guard let firstAddr = ifaddr else { return nil }
        
        for ifptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let interface = ifptr.pointee
            let addrFamily = interface.ifa_addr.pointee.sa_family
            
            if addrFamily == UInt8(AF_INET) {
                let name = String(cString: interface.ifa_name)
                
                if name == "en0" || name == "en1" {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(interface.ifa_addr,
                              socklen_t(interface.ifa_addr.pointee.sa_len),
                              &hostname,
                              socklen_t(hostname.count),
                              nil,
                              socklen_t(0),
                              NI_NUMERICHOST)
                    address = String(cString: hostname)
                }
            }
        }
        
        freeifaddrs(ifaddr)
        return address
    }
    
    private func extractSubnet(from ipAddress: String) -> String {
        let components = ipAddress.split(separator: ".")
        guard components.count == 4 else { return "192.168.1" }
        return "\(components[0]).\(components[1]).\(components[2])"
    }
}

