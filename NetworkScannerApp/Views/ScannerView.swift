//
//  ScannerView.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import SwiftUI

struct ScannerView: View {
    @StateObject private var viewModel = ScannerViewModel()
    @State private var showScanTypeSheet = false
    @State private var selectedScanType: ScanSession.ScanType = .both
    
    var body: some View {
        NavigationView {
            ZStack {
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
                
                // Кнопка сканирования
                VStack {
                    Spacer()
                    scanButton
                }
            }
            .navigationTitle("Сканирование")
            .alert(isPresented: $viewModel.showAlert) {
                Alert(
                    title: Text("Уведомление"),
                    message: Text(viewModel.alertMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
            .sheet(isPresented: $showScanTypeSheet) {
                scanTypeSelectionSheet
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
                TextField("Поиск устройств...", text: $viewModel.searchText)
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
            
            // Фильтры
            Picker("Тип устройства", selection: $viewModel.selectedFilter) {
                ForEach(ScannerViewModel.DeviceTypeFilter.allCases, id: \.self) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)
            
            // Прогресс сканирования
            if viewModel.isScanning {
                HStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                    Text("Сканирование...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(viewModel.scanProgress * 100))%")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
    }
    
    private var deviceList: some View {
        List {
            ForEach(viewModel.filteredDevices) { device in
                NavigationLink(destination: DeviceDetailView(device: device, viewModel: viewModel)) {
                    DeviceRowView(device: device)
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.slash")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.gray)
            
            Text("Устройства не найдены")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Нажмите кнопку сканирования для поиска устройств")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var scanButton: some View {
        Button(action: {
            if viewModel.isScanning {
                viewModel.stopScanning()
            } else {
                showScanTypeSheet = true
            }
        }) {
            HStack {
                Image(systemName: viewModel.isScanning ? "stop.fill" : "antenna.radiowaves.left.and.right")
                Text(viewModel.isScanning ? "Остановить" : "Начать сканирование")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(viewModel.isScanning ? Color.red : Color.blue)
            .cornerRadius(15)
            .shadow(radius: 5)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }
    
    private var scanTypeSelectionSheet: some View {
        NavigationView {
            List {
                ForEach([ScanSession.ScanType.bluetooth, .lan, .both], id: \.self) { type in
                    Button(action: {
                        selectedScanType = type
                        showScanTypeSheet = false
                        viewModel.startScanning(type: type)
                    }) {
                        HStack {
                            Image(systemName: iconForScanType(type))
                                .foregroundColor(.blue)
                                .frame(width: 30)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(type.rawValue)
                                    .font(.headline)
                                Text(descriptionForScanType(type))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Тип сканирования")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Отмена") {
                        showScanTypeSheet = false
                    }
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func iconForScanType(_ type: ScanSession.ScanType) -> String {
        switch type {
        case .bluetooth:
            return "dot.radiowaves.left.and.right"
        case .lan:
            return "network"
        case .both:
            return "antenna.radiowaves.left.and.right"
        }
    }
    
    private func descriptionForScanType(_ type: ScanSession.ScanType) -> String {
        switch type {
        case .bluetooth:
            return "Сканирование Bluetooth устройств"
        case .lan:
            return "Сканирование локальной сети"
        case .both:
            return "Сканирование обоих типов устройств"
        }
    }
}

#Preview {
    ScannerView()
}

