import Foundation
import IOKit.ps

/// Monitors battery health, cycle count, and charging status using IOKit
class BatteryMonitor {
    
    /// Returns battery information, or nil if not available (desktop Mac)
    func getBatteryInfo() -> BatteryInfo? {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef],
              !sources.isEmpty else {
            return nil
        }
        
        for source in sources {
            guard let description = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: Any] else {
                continue
            }
            
            guard let type = description[kIOPSTypeKey] as? String,
                  type == kIOPSInternalBatteryType else {
                continue
            }
            
            let currentCapacity = description[kIOPSCurrentCapacityKey] as? Int ?? 0
            let isCharging = description[kIOPSIsChargingKey] as? Bool ?? false
            
            // Get detailed info from AppleSmartBattery service
            let details = getBatteryDetails()
            
            // Health calculation using registry values
            var health: Double = 100
            if details.designCapacity > 0 {
                health = Double(details.maxCapacity) / Double(details.designCapacity) * 100
            }
            
            let currentCharge = Double(currentCapacity)
            
            return BatteryInfo(
                health: min(health, 100),
                cycleCount: details.cycleCount,
                isCharging: isCharging,
                currentCharge: currentCharge
            )
        }
        
        return nil
    }

    private struct BatteryDetails {
        var designCapacity: Int = 0
        var maxCapacity: Int = 0
        var cycleCount: Int = 0
    }
    
    /// Gets battery design capacity and cycle count from IOKit registry
    private func getBatteryDetails() -> BatteryDetails {
        var details = BatteryDetails()
        
        let serviceName = "AppleSmartBattery"
        var iterator: io_iterator_t = 0
        
        let result = IOServiceGetMatchingServices(
            kIOMainPortDefault,
            IOServiceMatching(serviceName),
            &iterator
        )
        
        guard result == KERN_SUCCESS else {
            return details
        }
        
        defer { IOObjectRelease(iterator) }
        
        var service = IOIteratorNext(iterator)
        while service != 0 {
            // Try to get Raw capacities first (more accurate for health)
            let rawMax = IORegistryEntryCreateCFProperty(service, "AppleRawMaxCapacity" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int
            let rawDesign = IORegistryEntryCreateCFProperty(service, "DesignCapacity" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int
            let maxCap = IORegistryEntryCreateCFProperty(service, "MaxCapacity" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int
            let cycles = IORegistryEntryCreateCFProperty(service, "CycleCount" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int
            
            if let m = rawMax ?? maxCap {
                details.maxCapacity = m
            }
            if let d = rawDesign {
                details.designCapacity = d
            }
            if let c = cycles {
                details.cycleCount = c
            }
            
            IOObjectRelease(service)
            service = IOIteratorNext(iterator)
        }
        
        return details
    }
}
