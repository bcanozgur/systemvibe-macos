import SwiftUI

@main
struct SystemVibeApp: App {
    @StateObject private var systemMonitor = SystemMonitorService()
    
    var body: some Scene {
        MenuBarExtra {
            PopoverView()
                .environmentObject(systemMonitor)
        } label: {
            Image(systemName: "waveform.path.ecg")
                .symbolRenderingMode(.hierarchical)
        }
        .menuBarExtraStyle(.window)
    }
}
