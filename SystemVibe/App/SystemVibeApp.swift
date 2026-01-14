import SwiftUI

@main
struct SystemVibeApp: App {
    @StateObject private var systemMonitor = SystemMonitorService()
    
    var body: some Scene {
        MenuBarExtra {
            PopoverView()
                .environmentObject(systemMonitor)
        } label: {
            Image(systemName: "chart.bar.fill")
                .symbolRenderingMode(.hierarchical)
        }
        .menuBarExtraStyle(.window)
    }
}
