import SwiftUI

/// Section header with icon and title
struct SectionHeaderView: View {
    let icon: String
    let title: String
    let iconColor: Color
    
    init(_ title: String, icon: String, iconColor: Color = Theme.accent) {
        self.title = title
        self.icon = icon
        self.iconColor = iconColor
    }
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .font(.system(size: 12, weight: .semibold))
            
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
            
            Spacer()
        }
    }
}

#Preview {
    VStack(spacing: 10) {
        SectionHeaderView("CPU & Memory", icon: "cpu", iconColor: Theme.cpuColor)
        SectionHeaderView("Network", icon: "network", iconColor: Theme.uploadColor)
        SectionHeaderView("Battery", icon: "battery.100", iconColor: Theme.batteryColor)
    }
    .padding()
    .background(Theme.background)
}
