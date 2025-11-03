import Foundation
import UserNotifications
import Observation

@Observable
final class NotificationService {
    private let center = UNUserNotificationCenter.current()
    private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined

    @MainActor
    func prepare() async {
        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus
        if authorizationStatus == .notDetermined {
            // do not request automatically; triggered contextually elsewhere
        }
    }

    @MainActor
    func requestAuthorization() async {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            authorizationStatus = granted ? .authorized : .denied
        } catch {
            print("Notification authorization error: \(error)")
        }
    }

    func scheduleReminder(for horse: Horse) {
        guard let nextDueDate = horse.nextDueDate else { return }
        let content = UNMutableNotificationContent()
        content.title = "\(horse.name) is due soon"
        content.body = "Keep \(horse.name) on-cycle with Hoofie"
        content.sound = .default

        let triggerDate = Calendar.current.date(byAdding: .day, value: -7, to: nextDueDate) ?? nextDueDate
        let triggerComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)

        let request = UNNotificationRequest(identifier: "horse-\(horse.id)", content: content, trigger: trigger)
        center.add(request)
    }

    func scheduleAppointmentNotifications(_ appointment: Appointment) {
        let dayBefore = Calendar.current.date(byAdding: .day, value: -1, to: appointment.startTime) ?? appointment.startTime
        let morningOf = Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: appointment.startTime) ?? appointment.startTime
        let identifiers = [
            ("appt-day-before-\(appointment.id)", dayBefore, "Appointment tomorrow for \(appointment.client.name)", "Confirm your visit for \(appointment.client.name)") ,
            ("appt-morning-\(appointment.id)", morningOf, "Today: \(appointment.client.name)", "Tap to review the agenda")
        ]

        for (identifier, date, title, body) in identifiers {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default

            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            center.add(request)
        }
    }

    func cancelNotifications(for appointment: Appointment) {
        let identifiers = [
            "appt-day-before-\(appointment.id)",
            "appt-morning-\(appointment.id)"
        ]
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
}

private struct NotificationServiceKey: EnvironmentKey {
    static let defaultValue = NotificationService()
}

extension EnvironmentValues {
    var notificationService: NotificationService {
        get { self[NotificationServiceKey.self] }
        set { self[NotificationServiceKey.self] = newValue }
    }
}
