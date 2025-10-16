//
//  NetworkScannerApp.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import SwiftUI

@main
struct NetworkScannerApp: App {
    @StateObject private var persistenceController = PersistenceController.shared
    @State private var showLaunchScreen = true
    
    var body: some Scene {
        WindowGroup {
            if showLaunchScreen {
                LaunchView()
                    .onAppear {
                        // Переход к основному экрану через 2 секунды
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            withAnimation {
                                showLaunchScreen = false
                            }
                        }
                    }
            } else {
                MainTabView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
            }
        }
    }
}

