//
//  SettingsView.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("scanDuration") private var scanDuration: Double = 15.0
    @AppStorage("autoSaveScanResults") private var autoSaveScanResults = true
    @AppStorage("showNotifications") private var showNotifications = true
    
    var body: some View {
        NavigationView {
            Form {
                // Настройки сканирования
                Section(header: Text("Сканирование")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Длительность сканирования")
                            Spacer()
                            Text("\(Int(scanDuration)) сек")
                                .foregroundColor(.secondary)
                        }
                        
                        Slider(value: $scanDuration, in: 5...30, step: 5)
                            .accentColor(.blue)
                    }
                    
                    Toggle("Автосохранение результатов", isOn: $autoSaveScanResults)
                }
                
                // Уведомления
                Section(header: Text("Уведомления")) {
                    Toggle("Показывать уведомления", isOn: $showNotifications)
                }
                
                // Разрешения
                Section(header: Text("Разрешения")) {
                    NavigationLink(destination: PermissionsView()) {
                        HStack {
                            Image(systemName: "lock.shield")
                                .foregroundColor(.blue)
                            Text("Управление разрешениями")
                        }
                    }
                }
                
                // О приложении
                Section(header: Text("О приложении")) {
                    HStack {
                        Text("Версия")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Разработчик")
                        Spacer()
                        Text("Network Scanner Team")
                            .foregroundColor(.secondary)
                    }
                    
                    Link(destination: URL(string: "https://example.com/privacy")!) {
                        HStack {
                            Text("Политика конфиденциальности")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                        }
                    }
                }
                
                // Поддержка
                Section(header: Text("Поддержка")) {
                    Button(action: {
                        if let url = URL(string: "mailto:support@networkscanner.app") {
                            UIApplication.shared.open(url)
                        }
                    }) {
                        HStack {
                            Image(systemName: "envelope")
                                .foregroundColor(.blue)
                            Text("Связаться с поддержкой")
                        }
                    }
                }
            }
            .navigationTitle("Настройки")
        }
    }
}

// MARK: - Permissions View

struct PermissionsView: View {
    var body: some View {
        List {
            Section(header: Text("Необходимые разрешения")) {
                PermissionRow(
                    icon: "dot.radiowaves.left.and.right",
                    title: "Bluetooth",
                    description: "Для сканирования Bluetooth устройств",
                    color: .blue
                )
                
                PermissionRow(
                    icon: "network",
                    title: "Локальная сеть",
                    description: "Для сканирования устройств в LAN",
                    color: .green
                )
            }
            
            Section(footer: Text("Вы можете изменить разрешения в настройках iOS")) {
                Button(action: {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    HStack {
                        Image(systemName: "gear")
                            .foregroundColor(.blue)
                        Text("Открыть настройки iOS")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .navigationTitle("Разрешения")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Permission Row

struct PermissionRow: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    SettingsView()
}

