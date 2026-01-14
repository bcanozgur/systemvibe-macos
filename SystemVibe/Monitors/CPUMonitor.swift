import Foundation
import Darwin

/// Monitors CPU usage using Mach host processor info
class CPUMonitor {
    private var previousInfo: host_cpu_load_info?
    
    /// Returns CPU usage as a percentage (0-100)
    func getCPUUsage() -> Double {
        var numCPUs: natural_t = 0
        var cpuInfo: processor_info_array_t?
        var numCPUInfo: mach_msg_type_number_t = 0
        
        let result = host_processor_info(
            mach_host_self(),
            PROCESSOR_CPU_LOAD_INFO,
            &numCPUs,
            &cpuInfo,
            &numCPUInfo
        )
        
        guard result == KERN_SUCCESS, let info = cpuInfo else {
            return 0
        }
        
        defer {
            let size = Int(numCPUInfo) * MemoryLayout<Int32>.size
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: info), vm_size_t(size))
        }
        
        var totalUser: UInt64 = 0
        var totalSystem: UInt64 = 0
        var totalIdle: UInt64 = 0
        var totalNice: UInt64 = 0
        
        for i in 0..<Int(numCPUs) {
            let offset = Int(CPU_STATE_MAX) * i
            totalUser += UInt64(info[offset + Int(CPU_STATE_USER)])
            totalSystem += UInt64(info[offset + Int(CPU_STATE_SYSTEM)])
            totalIdle += UInt64(info[offset + Int(CPU_STATE_IDLE)])
            totalNice += UInt64(info[offset + Int(CPU_STATE_NICE)])
        }
        
        let currentInfo = host_cpu_load_info(
            cpu_ticks: (
                UInt32(totalUser),
                UInt32(totalSystem),
                UInt32(totalIdle),
                UInt32(totalNice)
            )
        )
        
        defer { previousInfo = currentInfo }
        
        guard let prev = previousInfo else {
            return 0
        }
        
        let userDiff = totalUser - UInt64(prev.cpu_ticks.0)
        let systemDiff = totalSystem - UInt64(prev.cpu_ticks.1)
        let idleDiff = totalIdle - UInt64(prev.cpu_ticks.2)
        let niceDiff = totalNice - UInt64(prev.cpu_ticks.3)
        
        let totalTicks = userDiff + systemDiff + idleDiff + niceDiff
        guard totalTicks > 0 else { return 0 }
        
        let usedTicks = userDiff + systemDiff + niceDiff
        return Double(usedTicks) / Double(totalTicks) * 100
    }
}
