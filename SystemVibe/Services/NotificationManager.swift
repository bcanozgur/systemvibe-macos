import Foundation
import UserNotifications

/// Manages system notifications for alerts
class NotificationManager {
    private var lastCPUAlertTime: Date?
    private var lastMemoryAlertTime: Date?
    private let alertCooldown: TimeInterval = 60 // 1 minute between same alerts
    
    /// Request permission to send notifications
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
    
    /// Send high CPU usage alert
    func sendCPUAlert(usage: Double) {
        guard shouldSendAlert(lastAlertTime: lastCPUAlertTime) else { return }
        lastCPUAlertTime = Date()
        
        let content = UNMutableNotificationContent()
        content.title = "High CPU Usage"
        content.body = String(format: "CPU usage is at %.1f%%", usage)
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: "cpu-alert-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    /// Send high memory usage alert
    func sendMemoryAlert(usage: Double) {
        guard shouldSendAlert(lastAlertTime: lastMemoryAlertTime) else { return }
        lastMemoryAlertTime = Date()
        
        let content = UNMutableNotificationContent()
        content.title = "High Memory Usage"
        content.body = String(format: "Memory usage is at %.1f%%", usage)
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: "memory-alert-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    private func shouldSendAlert(lastAlertTime: Date?) -> Bool {
        guard let lastTime = lastAlertTime else { return true }
        return Date().timeIntervalSince(lastTime) >= alertCooldown
    }
}
