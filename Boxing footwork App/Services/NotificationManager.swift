import Foundation
import UserNotifications

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    private let reminderDays = [3, 5, 7] // Days after which to send reminders
    
    private let notificationMessages = [
        3: (
            title: "Don't Break Your Streak! 🔥",
            body: "It's been 3 days! Time to get back and keep your momentum going."
        ),
        5: (
            title: "Miss Your Workouts? 🥊",
            body: "5 days without training. Let's get back to your boxing footwork routine!"
        ),
        7: (
            title: "We Miss You! 🥊",
            body: "A week has passed since your last workout. Jump back in and stay on track!"
        )
    ]
    
    @Published var isNotificationsEnabled: Bool = false {
        didSet {
            UserDefaults.standard.set(isNotificationsEnabled, forKey: "notificationsEnabled")
        }
    }
    
    private init() {
        isNotificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
        checkNotificationStatus()
    }
    
    func checkNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                print("Notification Status: \(settings.authorizationStatus.rawValue)")
                self.isNotificationsEnabled = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func requestNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                print("Notification Permission Granted: \(granted)")
                if let error = error {
                    print("Notification Permission Error: \(error)")
                }
                self.isNotificationsEnabled = granted
                if granted {
                    self.scheduleNotifications()
                }
            }
        }
    }
    
    func handleNotificationToggle(isEnabled: Bool) {
        if isEnabled {
            requestNotifications()
        } else {
            isNotificationsEnabled = false
            cancelAllNotifications()
        }
    }
    
    func scheduleNotifications() {
        guard isNotificationsEnabled else {
            print("Notifications not enabled, skipping scheduling")
            return
        }
        
        cancelAllNotifications()
        let now = Date()
        print("Scheduling notifications from: \(now)")
        
        for days in reminderDays {
            let content = UNMutableNotificationContent()
            let message = notificationMessages[days] ?? (
                title: "Time to Train! 💪",
                body: "It's been \(days) days! Time to get back to training."
            )
            
            content.title = message.title
            content.body = message.body
            content.sound = .default
            
            // Create date components for the trigger
            let triggerDate = Calendar.current.date(byAdding: .day, value: days, to: now)! //TODO: return days
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            
            print("Scheduling notification for: \(triggerDate)")
            
            let request = UNNotificationRequest(
                identifier: "workout-reminder-\(days)days",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error)")
                } else {
                    print("Successfully scheduled notification for \(days) days")
                }
            }
        }
        
        // Verify scheduled notifications
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            print("Currently scheduled notifications: \(requests.count)")
            for request in requests {
                if let trigger = request.trigger as? UNCalendarNotificationTrigger {
                    print("Notification scheduled for: \(trigger.dateComponents)")
                }
            }
        }
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("Cancelled all notifications")
    }
} 
