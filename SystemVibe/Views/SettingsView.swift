import SwiftUI

/// Settings view with preferences
struct SettingsView: View {
    @StateObject private var preferences = PreferencesManager.shared
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("Settings")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.textPrimary)
                
                Spacer()
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isPresented = false
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.textSecondary)
                }
                .buttonStyle(.plain)
            }
            
            Divider()
                .background(Theme.cardBackground)
            
            // Launch at Login
            Toggle(isOn: $preferences.launchAtLogin) {
                HStack(spacing: 8) {
                    Image(systemName: "power")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.accent)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Launch at Login")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("Start SystemVibe when you log in")
                            .font(.system(size: 10))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
            }
            .toggleStyle(SwitchToggleStyle(tint: Theme.accent))
            
            Divider()
                .background(Theme.cardBackground)
            
            // About
            VStack(alignment: .leading, spacing: 4) {
                Text("SystemVibe")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.textPrimary)
                
                Text("Version 1.0.0")
                    .font(.system(size: 10))
                    .foregroundColor(Theme.textSecondary)
            }
        }
        .padding(16)
        .background(Theme.background)
    }
}

#Preview {
    SettingsView(isPresented: .constant(true))
}
