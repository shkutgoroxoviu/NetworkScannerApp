//
//  HistoryView.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @State private var showClearAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Панель поиска и фильтрации
                searchAndFilterBar
                
                // Список устройств
                if viewModel.filteredDevices.isEmpty {
                    emptyStateView
                } else {
                    deviceList
                }
            }
            .navigationTitle("История")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(role: .destructive, action: {
                            showClearAlert = true
                        }) {
                            Label("Очистить историю", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .alert(isPresented: $showClearAlert) {
                Alert(
                    title: Text("Очистить историю"),
                    message: Text("Вы уверены, что хотите удалить всю историю сканирований?"),
                    primaryButton: .destructive(Text("Удалить")) {
                        viewModel.clearAllHistory()
                    },
                    secondaryButton: .cancel(Text("Отмена"))
                )
            }
            .onAppear {
                viewModel.loadData()
            }
        }
    }
    
    // MARK: - Components
    
    private var searchAndFilterBar: some View {
        VStack(spacing: 12) {
            // Поиск
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                TextField("Поиск в истории...", text: $viewModel.searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                
                if !viewModel.searchText.isEmpty {
                    Button(action: { viewModel.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(12)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .padding(.horizontal)
            
            // Фильтр по дате
            Picker("Период", selection: $viewModel.selectedDateFilter) {
                ForEach(HistoryViewModel.DateFilter.allCases, id: \.self) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)
            .onChange(of: viewModel.selectedDateFilter) { _ in
                viewModel.loadData()
            }
        }
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
    }
    
    private var deviceList: some View {
        List {
            // Статистика сессий
            if !viewModel.scanSessions.isEmpty {
                Section(header: Text("Последние сканирования")) {
                    ForEach(viewModel.scanSessions.prefix(3)) { session in
                        ScanSessionRow(session: session)
                    }
                }
            }
            
            // Список устройств
            Section(header: Text("Найденные устройства (\(viewModel.filteredDevices.count))")) {
                ForEach(viewModel.filteredDevices) { device in
                    NavigationLink(destination: HistoryDeviceDetailView(device: device)) {
                        DeviceRowView(device: device)
                    }
                }
                .onDelete { indexSet in
                    indexSet.forEach { index in
                        let device = viewModel.filteredDevices[index]
                        viewModel.deleteDevice(device)
                    }
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.arrow.circlepath")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.gray)
            
            Text("История пуста")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Здесь будут отображаться ранее найденные устройства")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Scan Session Row

struct ScanSessionRow: View {
    let session: ScanSession
    
    var body: some View {
        HStack {
            Image(systemName: iconForScanType)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(session.scanType.rawValue)
                    .font(.headline)
                
                Text(formatDate(session.startDate))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(session.devicesFound)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                
                Text("устройств")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var iconForScanType: String {
        switch session.scanType {
        case .bluetooth:
            return "dot.radiowaves.left.and.right"
        case .lan:
            return "network"
        case .both:
            return "antenna.radiowaves.left.and.right"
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

// MARK: - History Device Detail View

struct HistoryDeviceDetailView: View {
    let device: DeviceModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                // Иконка устройства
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
                
                // Информация
                VStack(spacing: 15) {
                    Text(device.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    if let uuid = device.uuid {
                        DetailRow(icon: "number", title: "UUID", value: uuid)
                    }
                    
                    if let rssi = device.rssi {
                        DetailRow(icon: "antenna.radiowaves.left.and.right", title: "RSSI", value: "\(rssi) dBm")
                    }
                    
                    if let ipAddress = device.ipAddress {
                        DetailRow(icon: "network", title: "IP адрес", value: ipAddress)
                    }
                    
                    if let macAddress = device.macAddress {
                        DetailRow(icon: "briefcase.fill", title: "MAC адрес", value: macAddress)
                    }
                    
                    Divider()
                    
                    DetailRow(icon: "clock.fill", title: "Обнаружено", value: formatDate(device.discoveryDate))
                    DetailRow(icon: "clock.arrow.circlepath", title: "Последний раз", value: formatDate(device.lastSeen))
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(15)
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                .padding()
            }
        }
        .navigationTitle("Детали")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var iconForDevice: String {
        device.deviceType == .bluetooth ? "dot.radiowaves.left.and.right" : "network"
    }
    
    private var colorForDeviceType: Color {
        device.deviceType == .bluetooth ? .blue : .green
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: date)
    }
}

#Preview {
    HistoryView()
}

