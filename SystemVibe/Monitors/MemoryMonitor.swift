import Foundation
import Darwin

/// Monitors memory (RAM) usage using Mach host statistics
class MemoryMonitor {
    
    /// Returns memory information including used and total RAM
    func getMemoryInfo() -> MemoryInfo {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        
        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        
        guard result == KERN_SUCCESS else {
            return MemoryInfo()
        }
        
        let pageSize = UInt64(vm_kernel_page_size)
        
        // Calculate memory usage
        let active = UInt64(stats.active_count) * pageSize
        let wired = UInt64(stats.wire_count) * pageSize
        let compressed = UInt64(stats.compressor_page_count) * pageSize
        
        // Used memory is active + wired + compressed
        let used = active + wired + compressed
        
        // Get total physical memory
        let total = getPhysicalMemory()
        
        return MemoryInfo(used: used, total: total)
    }
    
    private func getPhysicalMemory() -> UInt64 {
        var size: size_t = MemoryLayout<UInt64>.size
        var memory: UInt64 = 0
        sysctlbyname("hw.memsize", &memory, &size, nil, 0)
        return memory
    }
}
