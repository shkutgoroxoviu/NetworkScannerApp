//
//  Extensions.swift
//  NetworkScannerApp
//
//  Created by NetworkScanner on 16.10.2025.
//

import Foundation
import SwiftUI

// MARK: - Color Extensions

extension Color {
    static let appPrimary = Color.blue
    static let appSecondary = Color.purple
    static let appBackground = Color(.systemBackground)
    static let appCardBackground = Color(.secondarySystemBackground)
}

// MARK: - View Extensions

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color.appCardBackground)
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

// MARK: - String Extensions

extension String {
    var isValidIPAddress: Bool {
        let parts = self.split(separator: ".")
        guard parts.count == 4 else { return false }
        
        return parts.allSatisfy { part in
            guard let number = Int(part), number >= 0, number <= 255 else {
                return false
            }
            return true
        }
    }
    
    var isValidMACAddress: Bool {
        let pattern = "^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$"
        return self.range(of: pattern, options: .regularExpression) != nil
    }
}

// MARK: - Date Extensions

extension Date {
    func timeAgoDisplay() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    func formatted(style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        formatter.timeStyle = style
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: self)
    }
}

