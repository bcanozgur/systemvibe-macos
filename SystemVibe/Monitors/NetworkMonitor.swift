import Foundation
import Darwin
import SystemConfiguration

/// Monitors network activity including upload/download speeds and IP addresses
class NetworkMonitor {
    private var previousBytesReceived: UInt64 = 0
    private var previousBytesSent: UInt64 = 0
    private var previousTimestamp: Date?
    
    /// Returns current network speed based on delta from last check
    func getNetworkSpeed() -> NetworkSpeed {
        let (received, sent) = getTotalBytes()
        let now = Date()
        
        defer {
            previousBytesReceived = received
            previousBytesSent = sent
            previousTimestamp = now
        }
        
        guard let prevTime = previousTimestamp else {
            return NetworkSpeed()
        }
        
        let elapsed = now.timeIntervalSince(prevTime)
        guard elapsed > 0 else { return NetworkSpeed() }
        
        let downloadDelta = received > previousBytesReceived ? received - previousBytesReceived : 0
        let uploadDelta = sent > previousBytesSent ? sent - previousBytesSent : 0
        
        return NetworkSpeed(
            uploadBytesPerSec: UInt64(Double(uploadDelta) / elapsed),
            downloadBytesPerSec: UInt64(Double(downloadDelta) / elapsed)
        )
    }
    
    /// Returns the local IP address (IPv4)
    func getLocalIP() -> String {
        var address: String = "N/A"
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else {
            return address
        }
        
        defer { freeifaddrs(ifaddr) }
        
        for ptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let interface = ptr.pointee
            let addrFamily = interface.ifa_addr.pointee.sa_family
            
            // Check for IPv4
            if addrFamily == UInt8(AF_INET) {
                let name = String(cString: interface.ifa_name)
                
                // Prefer en0 (Wi-Fi) or en1, skip lo0 (loopback)
                if name == "en0" || name == "en1" {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(
                        interface.ifa_addr,
                        socklen_t(interface.ifa_addr.pointee.sa_len),
                        &hostname,
                        socklen_t(hostname.count),
                        nil,
                        0,
                        NI_NUMERICHOST
                    )
                    address = String(cString: hostname)
                    if name == "en0" { break } // Prefer en0
                }
            }
        }
        
        return address
    }
    
    /// Returns total bytes received and sent across all interfaces
    private func getTotalBytes() -> (received: UInt64, sent: UInt64) {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else {
            return (0, 0)
        }
        
        defer { freeifaddrs(ifaddr) }
        
        var totalReceived: UInt64 = 0
        var totalSent: UInt64 = 0
        
        for ptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let interface = ptr.pointee
            let name = String(cString: interface.ifa_name)
            
            // Only count physical interfaces (en0, en1, etc.)
            guard name.hasPrefix("en") else { continue }
            
            if let data = interface.ifa_data {
                let networkData = data.assumingMemoryBound(to: if_data.self).pointee
                totalReceived += UInt64(networkData.ifi_ibytes)
                totalSent += UInt64(networkData.ifi_obytes)
            }
        }
        
        return (totalReceived, totalSent)
    }
}
