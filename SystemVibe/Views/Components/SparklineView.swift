import SwiftUI
import Charts

/// Mini sparkline chart for showing metric history
struct SparklineView: View {
    let data: [MetricDataPoint]
    let color: Color
    let height: CGFloat
    
    init(data: [MetricDataPoint], color: Color, height: CGFloat = 30) {
        self.data = data
        self.color = color
        self.height = height
    }
    
    var body: some View {
        if data.count > 1 {
            Chart(data) { point in
                LineMark(
                    x: .value("Time", point.timestamp),
                    y: .value("Value", point.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [color, color.opacity(0.5)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                
                AreaMark(
                    x: .value("Time", point.timestamp),
                    y: .value("Value", point.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [color.opacity(0.3), color.opacity(0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .chartYScale(domain: 0...max(maxValue, 1))
            .frame(height: height)
        } else {
            // Placeholder when no data
            RoundedRectangle(cornerRadius: 4)
                .fill(color.opacity(0.1))
                .frame(height: height)
                .overlay(
                    Text("Collecting data...")
                        .font(.caption2)
                        .foregroundColor(Theme.textSecondary)
                )
        }
    }
    
    private var maxValue: Double {
        data.map(\.value).max() ?? 100
    }
}

#Preview {
    VStack {
        SparklineView(
            data: (0..<30).map { i in
                MetricDataPoint(
                    value: Double.random(in: 20...80),
                    timestamp: Date().addingTimeInterval(Double(-30 + i))
                )
            },
            color: Theme.cpuColor
        )
        
        SparklineView(
            data: [],
            color: Theme.memoryColor
        )
    }
    .padding()
    .background(Theme.background)
}
