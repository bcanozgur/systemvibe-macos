import Foundation

/// Preview data for SwiftUI previews
struct PreviewData {
    static let sampleMetrics = SystemMetrics(
        cpuUsage: 45.2,
        memoryInfo: MemoryInfo(used: 10_737_418_240, total: 17_179_869_184),
        networkSpeed: NetworkSpeed(uploadBytesPerSec: 1_200_000, downloadBytesPerSec: 5_400_000),
        batteryInfo: BatteryInfo(health: 87.5, cycleCount: 342, isCharging: false, currentCharge: 68),
        localIP: "192.168.1.45",
        publicIP: "203.45.67.89",
        timestamp: Date()
    )
    
    static func generateHistory(count: Int = 30, range: ClosedRange<Double>) -> [MetricDataPoint] {
        (0..<count).map { i in
            MetricDataPoint(
                value: Double.random(in: range),
                timestamp: Date().addingTimeInterval(Double(-count + i))
            )
        }
    }
    
    static let cpuHistory = generateHistory(range: 30...60)
    static let memoryHistory = generateHistory(range: 60...70)
    static let uploadHistory = generateHistory(range: 0...2_000_000)
    static let downloadHistory = generateHistory(range: 0...10_000_000)
}
