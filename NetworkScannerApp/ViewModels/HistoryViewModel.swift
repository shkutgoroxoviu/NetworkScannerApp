//
//  HistoryViewModel.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import Foundation
import Combine

class HistoryViewModel: ObservableObject {
    @Published var devices: [DeviceModel] = []
    @Published var scanSessions: [ScanSession] = []
    @Published var searchText: String = ""
    @Published var selectedDateFilter: DateFilter = .all
    @Published var filteredDevices: [DeviceModel] = []
    
    private let persistenceController: PersistenceController
    private var cancellables = Set<AnyCancellable>()
    
    enum DateFilter: String, CaseIterable {
        case all = "Все время"
        case today = "Сегодня"
        case week = "Неделя"
        case month = "Месяц"
        
        var date: Date? {
            let calendar = Calendar.current
            switch self {
            case .all:
                return nil
            case .today:
                return calendar.startOfDay(for: Date())
            case .week:
                return calendar.date(byAdding: .day, value: -7, to: Date())
            case .month:
                return calendar.date(byAdding: .month, value: -1, to: Date())
            }
        }
    }
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
        setupBindings()
        loadData()
    }
    
    private func setupBindings() {
        $searchText
            .combineLatest($selectedDateFilter, $devices)
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] searchText, filter, devices in
                self?.applyFilters(searchText: searchText, filter: filter, devices: devices)
            }
            .store(in: &cancellables)
    }
    
    func loadData() {
        let filterDate = selectedDateFilter.date
        devices = persistenceController.fetchDevices(filterByDate: filterDate)
        scanSessions = persistenceController.fetchScanSessions()
        applyFilters(searchText: searchText, filter: selectedDateFilter, devices: devices)
    }
    
    private func applyFilters(searchText: String, filter: DateFilter, devices: [DeviceModel]) {
        var result = devices
        
        // Фильтр по дате
        if let filterDate = filter.date {
            result = result.filter { $0.discoveryDate >= filterDate }
        }
        
        // Фильтр по поиску
        if !searchText.isEmpty {
            result = result.filter { device in
                device.name.localizedCaseInsensitiveContains(searchText) ||
                device.ipAddress?.localizedCaseInsensitiveContains(searchText) == true ||
                device.macAddress?.localizedCaseInsensitiveContains(searchText) == true ||
                device.uuid?.localizedCaseInsensitiveContains(searchText) == true
            }
        }
        
        filteredDevices = result
    }
    
    func deleteDevice(_ device: DeviceModel) {
        persistenceController.deleteDevice(device)
        loadData()
    }
    
    func clearAllHistory() {
        devices.forEach { persistenceController.deleteDevice($0) }
        loadData()
    }
}

