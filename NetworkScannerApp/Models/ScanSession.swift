//
//  ScanSession.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import Foundation

struct ScanSession: Identifiable, Codable {
    var id: UUID
    var startDate: Date
    var endDate: Date?
    var devicesFound: Int
    var scanType: ScanType
    
    enum ScanType: String, Codable {
        case bluetooth = "Bluetooth"
        case lan = "LAN"
        case both = "Оба"
    }
    
    init(id: UUID = UUID(),
         startDate: Date = Date(),
         endDate: Date? = nil,
         devicesFound: Int = 0,
         scanType: ScanType = .both) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.devicesFound = devicesFound
        self.scanType = scanType
    }
}

