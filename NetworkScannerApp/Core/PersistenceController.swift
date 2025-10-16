//
//  PersistenceController.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import CoreData

class PersistenceController: ObservableObject {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "NetworkScanner")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                print("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    // MARK: - Device Operations
    
    func saveDevice(_ device: DeviceModel) {
        let context = container.viewContext
        let entity = DeviceEntity(context: context)
        
        entity.id = device.id
        entity.name = device.name
        entity.deviceType = device.deviceType.rawValue
        entity.status = device.status.rawValue
        entity.uuid = device.uuid
        entity.rssi = Int16(device.rssi ?? 0)
        entity.ipAddress = device.ipAddress
        entity.macAddress = device.macAddress
        entity.discoveryDate = device.discoveryDate
        entity.lastSeen = device.lastSeen
        
        do {
            try context.save()
        } catch {
            print("Failed to save device: \(error)")
        }
    }
    
    func fetchDevices(filterByName name: String? = nil, filterByDate date: Date? = nil) -> [DeviceModel] {
        let context = container.viewContext
        let request: NSFetchRequest<DeviceEntity> = DeviceEntity.fetchRequest()
        
        var predicates: [NSPredicate] = []
        
        if let name = name, !name.isEmpty {
            predicates.append(NSPredicate(format: "name CONTAINS[cd] %@", name))
        }
        
        if let date = date {
            predicates.append(NSPredicate(format: "discoveryDate >= %@", date as NSDate))
        }
        
        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }
        
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DeviceEntity.lastSeen, ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            return entities.compactMap { entity -> DeviceModel? in
                guard let id = entity.id,
                      let name = entity.name,
                      let deviceTypeRaw = entity.deviceType,
                      let deviceType = DeviceType(rawValue: deviceTypeRaw),
                      let statusRaw = entity.status,
                      let status = DeviceStatus(rawValue: statusRaw),
                      let discoveryDate = entity.discoveryDate,
                      let lastSeen = entity.lastSeen else {
                    return nil
                }
                
                return DeviceModel(
                    id: id,
                    name: name,
                    deviceType: deviceType,
                    status: status,
                    uuid: entity.uuid,
                    rssi: Int(entity.rssi),
                    ipAddress: entity.ipAddress,
                    macAddress: entity.macAddress,
                    discoveryDate: discoveryDate,
                    lastSeen: lastSeen
                )
            }
        } catch {
            print("Failed to fetch devices: \(error)")
            return []
        }
    }
    
    func deleteDevice(_ device: DeviceModel) {
        let context = container.viewContext
        let request: NSFetchRequest<DeviceEntity> = DeviceEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", device.id as CVarArg)
        
        do {
            let entities = try context.fetch(request)
            entities.forEach { context.delete($0) }
            try context.save()
        } catch {
            print("Failed to delete device: \(error)")
        }
    }
    
    // MARK: - Session Operations
    
    func saveScanSession(_ session: ScanSession) {
        let context = container.viewContext
        let entity = ScanSessionEntity(context: context)
        
        entity.id = session.id
        entity.startDate = session.startDate
        entity.endDate = session.endDate
        entity.devicesFound = Int32(session.devicesFound)
        entity.scanType = session.scanType.rawValue
        
        do {
            try context.save()
        } catch {
            print("Failed to save scan session: \(error)")
        }
    }
    
    func fetchScanSessions() -> [ScanSession] {
        let context = container.viewContext
        let request: NSFetchRequest<ScanSessionEntity> = ScanSessionEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ScanSessionEntity.startDate, ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            return entities.compactMap { entity -> ScanSession? in
                guard let id = entity.id,
                      let startDate = entity.startDate,
                      let scanTypeRaw = entity.scanType,
                      let scanType = ScanSession.ScanType(rawValue: scanTypeRaw) else {
                    return nil
                }
                
                return ScanSession(
                    id: id,
                    startDate: startDate,
                    endDate: entity.endDate,
                    devicesFound: Int(entity.devicesFound),
                    scanType: scanType
                )
            }
        } catch {
            print("Failed to fetch scan sessions: \(error)")
            return []
        }
    }
}

