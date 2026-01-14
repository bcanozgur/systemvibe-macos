import Foundation
import Combine

/// Main service that aggregates all system monitors and maintains historical data
class SystemMonitorService: ObservableObject, @unchecked Sendable {
    // MARK: - Published Properties
    @MainActor @Published var currentMetrics = SystemMetrics()
    @MainActor @Published var cpuHistory: [MetricDataPoint] = []
    @MainActor @Published var memoryHistory: [MetricDataPoint] = []
    @MainActor @Published var uploadHistory: [MetricDataPoint] = []
    @MainActor @Published var downloadHistory: [MetricDataPoint] = []
    
    // MARK: - Private Properties
    private let cpuMonitor = CPUMonitor()
    private let memoryMonitor = MemoryMonitor()
    private let networkMonitor = NetworkMonitor()
    private let batteryMonitor = BatteryMonitor()
    private let publicIPService = PublicIPService()
    private let notificationManager = NotificationManager()
    
    private var updateTimer: Timer?
    private var batteryTimer: Timer?
    private var publicIPTimer: Timer?
    
    private let maxHistoryPoints = 30 // 30 seconds of history
    private let updateInterval: TimeInterval = 1.0
    private let batteryUpdateInterval: TimeInterval = 86400.0 // 24 hours
    private let publicIPUpdateInterval: TimeInterval = 300.0 // 5 minutes
    
    // MARK: - Initialization
    @MainActor
    init() {
        startMonitoring()
    }
    
    deinit {
        stopMonitoring()
    }
    
    // MARK: - Public Methods
    @MainActor
    func startMonitoring() {
        // Initial fetch
        updateMetrics()
        updateBattery()
        Task {
            await updatePublicIP()
        }
        
        // Set up timers
        updateTimer = Timer.scheduledTimer(withTimeInterval: updateInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateMetrics()
            }
        }
        
        batteryTimer = Timer.scheduledTimer(withTimeInterval: batteryUpdateInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateBattery()
            }
        }
        
        publicIPTimer = Timer.scheduledTimer(withTimeInterval: publicIPUpdateInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.updatePublicIP()
            }
        }
        
        // Request notification permissions
        notificationManager.requestPermission()
    }
    
    func stopMonitoring() {
        updateTimer?.invalidate()
        batteryTimer?.invalidate()
        publicIPTimer?.invalidate()
        updateTimer = nil
        batteryTimer = nil
        publicIPTimer = nil
    }
    
    // MARK: - Private Methods
    @MainActor
    private func updateMetrics() {
        let now = Date()
        
        // CPU
        let cpuUsage = cpuMonitor.getCPUUsage()
        currentMetrics.cpuUsage = cpuUsage
        appendToHistory(&cpuHistory, value: cpuUsage, timestamp: now)
        
        // Memory
        let memoryInfo = memoryMonitor.getMemoryInfo()
        currentMetrics.memoryInfo = memoryInfo
        appendToHistory(&memoryHistory, value: memoryInfo.percentage, timestamp: now)
        
        // Network
        let networkSpeed = networkMonitor.getNetworkSpeed()
        currentMetrics.networkSpeed = networkSpeed
        appendToHistory(&uploadHistory, value: Double(networkSpeed.uploadBytesPerSec), timestamp: now)
        appendToHistory(&downloadHistory, value: Double(networkSpeed.downloadBytesPerSec), timestamp: now)
        
        // Local IP (less frequent update needed, but we get it with network data)
        currentMetrics.localIP = networkMonitor.getLocalIP()
        
        currentMetrics.timestamp = now
        
        // Check for alerts
        checkAlerts()
    }
    
    @MainActor
    private func updateBattery() {
        currentMetrics.batteryInfo = batteryMonitor.getBatteryInfo()
    }
    
    @MainActor
    private func updatePublicIP() async {
        let ip = await publicIPService.getPublicIP()
        currentMetrics.publicIP = ip
    }
    
    @MainActor
    private func appendToHistory(_ history: inout [MetricDataPoint], value: Double, timestamp: Date) {
        history.append(MetricDataPoint(value: value, timestamp: timestamp))
        
        // Trim to max history points
        if history.count > maxHistoryPoints {
            history.removeFirst(history.count - maxHistoryPoints)
        }
    }
    
    @MainActor
    private func checkAlerts() {
        // High CPU alert
        if currentMetrics.cpuUsage > 90 {
            notificationManager.sendCPUAlert(usage: currentMetrics.cpuUsage)
        }
        
        // High memory alert
        if currentMetrics.memoryInfo.percentage > 85 {
            notificationManager.sendMemoryAlert(usage: currentMetrics.memoryInfo.percentage)
        }
    }
}
