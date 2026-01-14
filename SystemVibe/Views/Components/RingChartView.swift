import SwiftUI

/// Circular progress ring chart
struct RingChartView: View {
    let progress: Double // 0-100
    let color: Color
    let size: CGFloat
    let lineWidth: CGFloat
    
    init(progress: Double, color: Color, size: CGFloat = 60, lineWidth: CGFloat = 6) {
        self.progress = min(max(progress, 0), 100)
        self.color = color
        self.size = size
        self.lineWidth = lineWidth
    }
    
    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(
                    color.opacity(0.2),
                    lineWidth: lineWidth
                )
            
            // Progress ring
            Circle()
                .trim(from: 0, to: progress / 100)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [color, color.opacity(0.6)]),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: progress)
            
            // Glow effect
            Circle()
                .trim(from: 0, to: progress / 100)
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .blur(radius: 4)
                .opacity(0.5)
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    VStack(spacing: 20) {
        RingChartView(progress: 45, color: Theme.cpuColor)
        RingChartView(progress: 75, color: Theme.memoryColor)
        RingChartView(progress: 90, color: Theme.danger)
    }
    .padding()
    .background(Theme.background)
}
