import SwiftUI

/// Network section showing upload/download speeds and IP addresses
struct NetworkSectionView: View {
    let networkSpeed: NetworkSpeed
    let uploadHistory: [MetricDataPoint]
    let downloadHistory: [MetricDataPoint]
    let localIP: String
    let publicIP: String
    
    @State private var isNetworkExpanded = true
    @State private var isIPsExpanded = true
    
    var body: some View {
        VStack(spacing: 0) {
            // Main Network Header
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isNetworkExpanded.toggle()
                }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "network")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Theme.uploadColor)
                    
                    Text("Network")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(isNetworkExpanded ? 90 : 0))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Theme.cardBackground)
                .cornerRadius(isNetworkExpanded ? 0 : 8)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            if isNetworkExpanded {
                VStack(spacing: 8) {
                    // Speed cards
                    HStack(spacing: 6) {
                        speedCard(
                            title: "Upload",
                            value: networkSpeed.formattedUpload,
                            color: Theme.uploadColor,
                            icon: "arrow.up",
                            history: uploadHistory
                        )
                        
                        speedCard(
                            title: "Download",
                            value: networkSpeed.formattedDownload,
                            color: Theme.downloadColor,
                            icon: "arrow.down",
                            history: downloadHistory
                        )
                    }
                    
                    // IP Addresses (Sub Header)
                    VStack(spacing: 0) {
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                isIPsExpanded.toggle()
                            }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "network")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(Theme.accent)
                                
                                Text("IP Addresses")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(Theme.textPrimary)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(.white)
                                    .rotationEffect(.degrees(isIPsExpanded ? 90 : 0))
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Theme.background.opacity(0.3))
                            .cornerRadius(isIPsExpanded ? 0 : 6)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        
                        if isIPsExpanded {
                            HStack(spacing: 12) {
                                IPAddressRow(label: "Local", value: localIP, icon: "wifi")
                                IPAddressRow(label: "Public", value: publicIP, icon: "globe")
                            }
                            .padding(8)
                            .background(Theme.background.opacity(0.2))
                            .cornerRadius(6)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                }
                .padding(8)
                .background(Theme.cardBackground.opacity(0.3))
                .cornerRadius(8)
                .padding(.horizontal, 1)
                .padding(.bottom, 2)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Theme.cardBackground)
        .cornerRadius(8)
    }
    
    private func speedCard(title: String, value: String, color: Color, icon: String, history: [MetricDataPoint]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
            }
            
            Text(value)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(Theme.textPrimary)
            
            SparklineView(data: history, color: color, height: 16)
        }
        .padding(6)
        .frame(maxWidth: .infinity)
        .background(Theme.background.opacity(0.3))
        .cornerRadius(6)
    }
}

struct IPAddressRow: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundColor(Theme.accent)
            
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                
                Text(value)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(Theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
