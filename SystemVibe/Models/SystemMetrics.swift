import Foundation

/// Represents a snapshot of system metrics at a point in time
struct SystemMetrics {
    var cpuUsage: Double = 0           // 0-100
    var memoryInfo: MemoryInfo = MemoryInfo()
    var networkSpeed: NetworkSpeed = NetworkSpeed()
    var batteryInfo: BatteryInfo? = nil
    var localIP: String = "N/A"
    var publicIP: String = "Fetching..."
    var timestamp: Date = Date()
}

/// Memory usage information
struct MemoryInfo {
    var used: UInt64 = 0      // bytes
    var total: UInt64 = 0     // bytes
    
    var percentage: Double {
        guard total > 0 else { return 0 }
        return Double(used) / Double(total) * 100
    }
    
    var usedGB: Double {
        Double(used) / 1_073_741_824 // 1024^3
    }
    
    var totalGB: Double {
        Double(total) / 1_073_741_824
    }
}

/// Network upload/download speeds
struct NetworkSpeed {
    var uploadBytesPerSec: UInt64 = 0
    var downloadBytesPerSec: UInt64 = 0
    
    var formattedUpload: String {
        formatBytes(uploadBytesPerSec)
    }
    
    var formattedDownload: String {
        formatBytes(downloadBytesPerSec)
    }
    
    private func formatBytes(_ bytes: UInt64) -> String {
        let kb = Double(bytes) / 1024
        let mb = kb / 1024
        
        if mb >= 1 {
            return String(format: "%.1f MB/s", mb)
        } else if kb >= 1 {
            return String(format: "%.1f KB/s", kb)
        } else {
            return String(format: "%d B/s", bytes)
        }
    }
}

/// Battery health and cycle information
struct BatteryInfo {
    var health: Double = 100       // 0-100 (max capacity percentage)
    var cycleCount: Int = 0
    var isCharging: Bool = false
    var currentCharge: Double = 100 // Current battery level 0-100
    
    var healthStatus: HealthStatus {
        if health >= 80 {
            return .good
        } else if health >= 50 {
            return .fair
        } else {
            return .poor
        }
    }
    
    var cycleStatus: CycleStatus {
        if cycleCount < 500 {
            return .good
        } else if cycleCount < 1000 {
            return .moderate
        } else {
            return .high
        }
    }
    
    enum HealthStatus {
        case good, fair, poor
        
        var color: String {
            switch self {
            case .good: return "green"
            case .fair: return "yellow"
            case .poor: return "red"
            }
        }
    }
    
    enum CycleStatus {
        case good, moderate, high
    }
}

/// Historical data point for sparkline charts
struct MetricDataPoint: Identifiable {
    let id = UUID()
    let value: Double
    let timestamp: Date
}
