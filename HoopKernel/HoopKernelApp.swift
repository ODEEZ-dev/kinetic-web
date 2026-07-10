// HoopKernelApp.swift
import SwiftUI
import SwiftData
import RevenueCat

@main
struct HoopKernelApp: App {
    init() {
        // RevenueCat configuration
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: "YOUR_REVENUECAT_API_KEY")
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Session.self, DeviationReport.self])
    }
}