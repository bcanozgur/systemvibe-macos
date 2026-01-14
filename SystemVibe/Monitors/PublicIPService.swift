import Foundation

/// Fetches public IP address from an external API
class PublicIPService {
    private let apiURL = URL(string: "https://api.ipify.org")!
    private var cachedIP: String?
    private var lastFetchTime: Date?
    private let refreshInterval: TimeInterval = 300 // 5 minutes
    
    /// Fetches the public IP address
    /// Uses cached value if available and not expired
    func getPublicIP() async -> String {
        // Check cache
        if let cached = cachedIP,
           let lastFetch = lastFetchTime,
           Date().timeIntervalSince(lastFetch) < refreshInterval {
            return cached
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: apiURL)
            if let ip = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) {
                cachedIP = ip
                lastFetchTime = Date()
                return ip
            }
        } catch {
            print("Failed to fetch public IP: \(error)")
        }
        
        return cachedIP ?? "N/A"
    }
    
    /// Forces a refresh of the public IP
    func forceRefresh() async -> String {
        cachedIP = nil
        lastFetchTime = nil
        return await getPublicIP()
    }
}
