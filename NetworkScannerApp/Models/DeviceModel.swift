//
//  DeviceModel.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import Foundation

enum DeviceType: String, Codable {
    case bluetooth = "Bluetooth"
    case lan = "LAN"
}

enum DeviceStatus: String, Codable {
    case discovered = "Обнаружено"
    case connecting = "Подключение"
    case connected = "Подключено"
    case disconnected = "Отключено"
    case unknown = "Неизвестно"
}

struct DeviceModel: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var deviceType: DeviceType
    var status: DeviceStatus
    
    // Bluetooth специфичные поля
    var uuid: String?
    var rssi: Int?
    
    // LAN специфичные поля
    var ipAddress: String?
    var macAddress: String?
    
    var discoveryDate: Date
    var lastSeen: Date
    
    init(id: UUID = UUID(),
         name: String,
         deviceType: DeviceType,
         status: DeviceStatus = .discovered,
         uuid: String? = nil,
         rssi: Int? = nil,
         ipAddress: String? = nil,
         macAddress: String? = nil,
         discoveryDate: Date = Date(),
         lastSeen: Date = Date()) {
        self.id = id
        self.name = name
        self.deviceType = deviceType
        self.status = status
        self.uuid = uuid
        self.rssi = rssi
        self.ipAddress = ipAddress
        self.macAddress = macAddress
        self.discoveryDate = discoveryDate
        self.lastSeen = lastSeen
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: DeviceModel, rhs: DeviceModel) -> Bool {
        lhs.id == rhs.id
    }
}

