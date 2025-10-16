//
//  DeviceDetailView.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import SwiftUI

struct DeviceDetailView: View {
    let device: DeviceModel
    @ObservedObject var viewModel: ScannerViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                // Иконка устройства
                deviceIcon
                
                // Основная информация
                deviceInfoCard
                
                // Технические детали
                technicalDetailsCard
                
                // Кнопки действий (только для Bluetooth)
                if device.deviceType == .bluetooth {
                    actionButtons
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Детали устройства")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Components
    
    private var deviceIcon: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [colorForDeviceType, colorForDeviceType.opacity(0.6)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 120, height: 120)
            
            Image(systemName: iconForDevice)
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .foregroundColor(.white)
        }
        .padding(.top, 20)
    }
    
    private var deviceInfoCard: some View {
        VStack(spacing: 15) {
            Text(device.name)
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            HStack {
                Image(systemName: "circle.fill")
                    .font(.caption)
                    .foregroundColor(colorForStatus)
                Text(device.status.rawValue)
                    .font(.subheadline)
            }
            
            Divider()
            
            HStack {
                Image(systemName: "tag.fill")
                    .foregroundColor(.blue)
                Text("Тип:")
                    .foregroundColor(.secondary)
                Spacer()
                Text(device.deviceType.rawValue)
                    .fontWeight(.semibold)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    private var technicalDetailsCard: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Технические детали")
                .font(.headline)
                .padding(.bottom, 5)
            
            if let uuid = device.uuid {
                DetailRow(icon: "number", title: "UUID", value: uuid)
            }
            
            if let rssi = device.rssi {
                DetailRow(
                    icon: "antenna.radiowaves.left.and.right",
                    title: "Уровень сигнала",
                    value: "\(rssi) dBm"
                )
            }
            
            if let ipAddress = device.ipAddress {
                DetailRow(icon: "network", title: "IP адрес", value: ipAddress)
            }
            
            if let macAddress = device.macAddress {
                DetailRow(icon: "briefcase.fill", title: "MAC адрес", value: macAddress)
            }
            
            Divider()
            
            DetailRow(
                icon: "clock.fill",
                title: "Обнаружено",
                value: formatDate(device.discoveryDate)
            )
            
            DetailRow(
                icon: "clock.arrow.circlepath",
                title: "Последний раз",
                value: formatDate(device.lastSeen)
            )
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 15) {
            if device.status == .connected {
                Button(action: {
                    viewModel.disconnectFromDevice(device)
                }) {
                    HStack {
                        Image(systemName: "link.badge.minus")
                        Text("Отключиться")
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .cornerRadius(12)
                }
            } else if device.status == .discovered || device.status == .disconnected {
                Button(action: {
                    viewModel.connectToDevice(device)
                }) {
                    HStack {
                        Image(systemName: "link")
                        Text("Подключиться")
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
                }
            }
        }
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
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: date)
    }
}

// MARK: - Detail Row Component

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 25)
            
            Text(title)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
    }
}

#Preview {
    NavigationView {
        DeviceDetailView(
            device: DeviceModel(
                name: "iPhone 14 Pro",
                deviceType: .bluetooth,
                status: .connected,
                uuid: "123-456-789",
                rssi: -45
            ),
            viewModel: ScannerViewModel()
        )
    }
}

