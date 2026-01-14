import SwiftUI

/// Main popover view containing all metrics
struct PopoverView: View {
    @EnvironmentObject var systemMonitor: SystemMonitorService
    @State private var showSettings = false
    @State private var isPerformanceExpanded = true
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Header
                headerView
                
                Divider()
                    .background(Theme.cardBackground)
                
                // Content
                VStack(spacing: 6) {
                    // Performance Section
                    performanceSection
                    
                    // Network Section
                    NetworkSectionView(
                        networkSpeed: systemMonitor.currentMetrics.networkSpeed,
                        uploadHistory: systemMonitor.uploadHistory,
                        downloadHistory: systemMonitor.downloadHistory,
                        localIP: systemMonitor.currentMetrics.localIP,
                        publicIP: systemMonitor.currentMetrics.publicIP
                    )
                    
                    // Battery Section
                    BatterySectionView(
                        batteryInfo: systemMonitor.currentMetrics.batteryInfo
                    )
                }
                .padding(6)
            }
            .background(Theme.background)
            
            if showSettings {
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showSettings = false
                        }
                    }
                
                SettingsView(isPresented: $showSettings)
                    .background(Theme.background)
                    .cornerRadius(Theme.cornerRadius)
                    .shadow(radius: 10)
                    .transition(.scale.combined(with: .opacity))
                    .padding(20)
            }
        }
        .frame(width: Theme.popoverWidth)
        .onAppear {
            showSettings = false
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Theme.accentGradientStart, Theme.accentGradientEnd],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("SystemVibe")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
            
            Spacer()
            
            // Settings button
            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.textSecondary)
            }
            .buttonStyle(.plain)
            
            // Quit button
            Button(action: { NSApplication.shared.terminate(nil) }) {
                Image(systemName: "power")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8) // Reduced from 10 to 8
        .padding(.vertical, 8) // Reduced from 10 to 8
    }
    
    // MARK: - Performance Section
    private var performanceSection: some View {
        VStack(spacing: 0) {
            // Custom Header Button
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isPerformanceExpanded.toggle()
                }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "cpu")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Theme.cpuColor)
                    
                    Text("Performance")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(isPerformanceExpanded ? 90 : 0))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Theme.cardBackground)
                .cornerRadius(isPerformanceExpanded ? 0 : 8)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            if isPerformanceExpanded {
                HStack(spacing: 8) { // Reduced from 12 to 8
                    // CPU Card
                    MetricCardView(
                        title: "CPU",
                        value: String(format: "%.1f%%", systemMonitor.currentMetrics.cpuUsage),
                        progress: systemMonitor.currentMetrics.cpuUsage,
                        color: cpuColor,
                        history: systemMonitor.cpuHistory
                    )
                    
                    // Memory Card
                    MetricCardView(
                        title: "Memory",
                        value: String(format: "%.1f%%", systemMonitor.currentMetrics.memoryInfo.percentage),
                        subtitle: String(
                            format: "%.1f / %.0f GB",
                            systemMonitor.currentMetrics.memoryInfo.usedGB,
                            systemMonitor.currentMetrics.memoryInfo.totalGB
                        ),
                        progress: systemMonitor.currentMetrics.memoryInfo.percentage,
                        color: memoryColor,
                        history: systemMonitor.memoryHistory
                    )
                }
                .padding(8) // Reduced from 12 to 8
                .background(Theme.cardBackground.opacity(0.3))
                .cornerRadius(8)
                .padding(.horizontal, 1) // Tiny offset for visual separation
                .padding(.bottom, 2)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Theme.cardBackground)
        .cornerRadius(8)
    }
    
    // MARK: - Dynamic Colors
    private var cpuColor: Color {
        let usage = systemMonitor.currentMetrics.cpuUsage
        if usage > 90 { return Theme.danger }
        if usage > 70 { return Theme.warning }
        return Theme.cpuColor
    }
    
    private var memoryColor: Color {
        let usage = systemMonitor.currentMetrics.memoryInfo.percentage
        if usage > 85 { return Theme.danger }
        if usage > 70 { return Theme.warning }
        return Theme.memoryColor
    }
}
