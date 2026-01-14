import SwiftUI

/// Battery section showing health, cycle count, and charging status
struct BatterySectionView: View {
    let batteryInfo: BatteryInfo?
    
    @State private var isExpanded = true
    
    var body: some View {
        VStack(spacing: 0) {
            if let battery = batteryInfo {
                // Custom Header Button
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isExpanded.toggle()
                    }
                }) {
                    HStack(spacing: 12) {
                        RingChartView(
                            progress: battery.health,
                            color: healthColor(battery.health),
                            size: 28, // Reduced from 32
                            lineWidth: 3 // Reduced from 4
                        )
                        
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Battery Health")
                                .font(.system(size: 10, weight: .bold)) // Reduced from 11
                                .foregroundColor(Theme.textPrimary)
                            
                            Text(battery.isCharging ? "Charging..." : "On Battery")
                                .font(.system(size: 9, weight: .medium)) // Reduced from 10
                                .foregroundColor(Theme.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(isExpanded ? 90 : 0))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(Theme.cardBackground)
                    .cornerRadius(isExpanded ? 0 : 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
                if isExpanded {
                    VStack(spacing: 6) { // Reduced from 8
                        // Health percentage
                        batteryStatRow(
                            label: "Maximum Capacity",
                            value: String(format: "%.0f%%", battery.health),
                            icon: "heart.fill",
                            color: healthColor(battery.health)
                        )
                        
                        // Cycle count
                        batteryStatRow(
                            label: "Cycle Count",
                            value: "\(battery.cycleCount)",
                            icon: "arrow.triangle.2.circlepath",
                            color: cycleColor(battery.cycleCount)
                        )
                        
                        // Charging status
                        batteryStatRow(
                            label: "Power Source",
                            value: battery.isCharging ? "Power Adapter" : "Battery",
                            icon: battery.isCharging ? "bolt.fill" : "battery.100",
                            color: battery.isCharging ? Theme.warning : Theme.success
                        )
                    }
                    .padding(10) // Reduced from 12
                    .background(Theme.cardBackground.opacity(0.3))
                    .cornerRadius(8)
                    .padding(.horizontal, 1)
                    .padding(.bottom, 2)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            } else {
                // No battery (desktop Mac)
                HStack(spacing: 8) {
                    Image(systemName: "desktopcomputer")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.textSecondary)
                    
                    Text("Desktop Mac")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                    
                    Spacer()
                }
                .padding(8)
                .background(Theme.cardBackground)
                .cornerRadius(8)
            }
        }
        .background(Theme.cardBackground)
        .cornerRadius(8)
    }
    
    private func batteryStatRow(label: String, value: String, icon: String, color: Color) -> some View {
        HStack {
            Label {
                Text(label)
            } icon: {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 9))
            }
            .font(.system(size: 9, weight: .medium))
            .foregroundColor(Theme.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(Theme.textPrimary)
        }
    }
    
    // ... (rest of helper methods remain same)
    private func healthColor(_ health: Double) -> Color {
        if health >= 80 { return Theme.success }
        if health >= 50 { return Theme.warning }
        return Theme.danger
    }
    
    private func cycleColor(_ cycles: Int) -> Color {
        if cycles < 500 { return Theme.success }
        if cycles < 1000 { return Theme.warning }
        return Theme.danger
    }
}
