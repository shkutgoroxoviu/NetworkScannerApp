//
//  Constants.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import Foundation

enum Constants {
    // MARK: - Scan Settings
    enum Scan {
        static let defaultDuration: TimeInterval = 15.0
        static let minDuration: TimeInterval = 5.0
        static let maxDuration: TimeInterval = 30.0
        static let ipRangeStart = 1
        static let ipRangeEnd = 254
        static let connectionTimeout: TimeInterval = 0.5
    }
    
    // MARK: - UI Constants
    enum UI {
        static let cornerRadius: CGFloat = 15.0
        static let shadowRadius: CGFloat = 10.0
        static let padding: CGFloat = 20.0
        static let iconSize: CGFloat = 40.0
        static let animationDuration: Double = 0.3
    }
    
    // MARK: - Bluetooth Constants
    enum Bluetooth {
        static let invalidRSSI = 127
        static let strongSignalThreshold = -50
        static let weakSignalThreshold = -70
    }
    
    // MARK: - Messages
    enum Messages {
        static let bluetoothDisabled = "Bluetooth выключен. Пожалуйста, включите его в настройках."
        static let bluetoothUnauthorized = "Доступ к Bluetooth запрещен. Проверьте разрешения в настройках."
        static let bluetoothUnsupported = "Bluetooth не поддерживается на этом устройстве."
        static let networkUnavailable = "Не удалось определить локальный IP адрес"
        static let scanCompleted = "Сканирование завершено!"
        static let noDevicesFound = "Устройства не найдены"
    }
}

