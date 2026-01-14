import SwiftUI

/// Card displaying a single metric with ring chart and sparkline
struct MetricCardView: View {
    let title: String
    let value: String
    let subtitle: String?
    let progress: Double
    let color: Color
    let history: [MetricDataPoint]
    
    init(
        title: String,
        value: String,
        subtitle: String? = nil,
        progress: Double,
        color: Color,
        history: [MetricDataPoint]
    ) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.progress = progress
        self.color = color
        self.history = history
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header with ring
            HStack(spacing: 8) {
                RingChartView(progress: progress, color: color, size: 40, lineWidth: 4)
                
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                    
                    Text(value)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 9))
                            .foregroundColor(Theme.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                }
                
                Spacer(minLength: 0)
            }
            
            // Sparkline
            SparklineView(data: history, color: color, height: 24)
        }
        .padding(Theme.cardPadding)
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadius)
    }
}

#Preview {
    HStack(spacing: 10) {
        MetricCardView(
            title: "CPU",
            value: "45.2%",
            subtitle: nil,
            progress: 45.2,
            color: Theme.cpuColor,
            history: (0..<30).map { i in
                MetricDataPoint(
                    value: Double.random(in: 30...60),
                    timestamp: Date().addingTimeInterval(Double(-30 + i))
                )
            }
        )
        
        MetricCardView(
            title: "Memory",
            value: "67.8%",
            subtitle: "10.2 / 16 GB",
            progress: 67.8,
            color: Theme.memoryColor,
            history: (0..<30).map { i in
                MetricDataPoint(
                    value: Double.random(in: 60...80),
                    timestamp: Date().addingTimeInterval(Double(-30 + i))
                )
            }
        )
    }
    .padding()
    .background(Theme.background)
}
