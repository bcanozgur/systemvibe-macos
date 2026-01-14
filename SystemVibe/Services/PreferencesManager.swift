import Foundation
import ServiceManagement

/// Manages user preferences and settings
class PreferencesManager: ObservableObject {
    static let shared = PreferencesManager()
    
    private let launchAtLoginKey = "launchAtLogin"
    
    @Published var launchAtLogin: Bool {
        didSet {
            UserDefaults.standard.set(launchAtLogin, forKey: launchAtLoginKey)
            updateLaunchAtLogin()
        }
    }
    
    private init() {
        self.launchAtLogin = UserDefaults.standard.bool(forKey: launchAtLoginKey)
    }
    
    private func updateLaunchAtLogin() {
        do {
            if launchAtLogin {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Failed to update launch at login: \(error)")
        }
    }
}
