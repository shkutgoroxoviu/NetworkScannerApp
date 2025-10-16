//
//  DeviceRowView.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import SwiftUI

struct DeviceRowView: View {
    let device: DeviceModel
    
    var body: some View {
        HStack(spacing: 15) {
            // Иконка устройства
            Image(systemName: iconForDevice)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .foregroundColor(colorForDeviceType)
                .padding(10)
                .background(colorForDeviceType.opacity(0.15))
                .cornerRadius(10)
            
            // Информация об устройстве
            VStack(alignment: .leading, spacing: 6) {
                Text(device.name)
                    .font(.headline)
                    .lineLimit(1)
                
                HStack(spacing: 4) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 8))
                        .foregroundColor(colorForStatus)
                    
                    Text(device.status.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let ipAddress = device.ipAddress {
                    HStack(spacing: 4) {
                        Image(systemName: "network")
                            .font(.caption)
                        Text(ipAddress)
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }
                
                if let rssi = device.rssi {
                    HStack(spacing: 4) {
                        Image(systemName: signalIconForRSSI(rssi))
                            .font(.caption)
                        Text("\(rssi) dBm")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Стрелка навигации
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.caption)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Helpers
    
    private var iconForDevice: String {
        switch device.deviceType {
        case .bluetooth:
            return "dot.radiowaves.left.and.right"
        case .lan:
            return "network"
        }
    }
    
    private var colorForDeviceType: Color {
        switch device.deviceType {
        case .bluetooth:
            return .blue
        case .lan:
            return .green
        }
    }
    
    private var colorForStatus: Color {
        switch device.status {
        case .connected:
            return .green
        case .connecting:
            return .orange
        case .discovered:
            return .blue
        case .disconnected:
            return .red
        case .unknown:
            return .gray
        }
    }
    
    private func signalIconForRSSI(_ rssi: Int) -> String {
        if rssi > -50 {
            return "wifi"
        } else if rssi > -70 {
            return "wifi.slash"
        } else {
            return "wifi.exclamationmark"
        }
    }
}

#Preview {
    List {
        DeviceRowView(device: DeviceModel(
            name: "iPhone 14 Pro",
            deviceType: .bluetooth,
            status: .connected,
            uuid: "123-456",
            rssi: -45
        ))
        
        DeviceRowView(device: DeviceModel(
            name: "MacBook Pro",
            deviceType: .lan,
            status: .discovered,
            ipAddress: "192.168.1.100",
            macAddress: "00:11:22:33:44:55"
        ))
    }
}

