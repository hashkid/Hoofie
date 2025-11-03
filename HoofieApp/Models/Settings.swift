import Foundation
import SwiftData

@Model
final class Settings {
    static let singletonID = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!

    @Attribute(.unique) var id: UUID
    var defaultCycleWeeks: Int
    var defaultDuration: Int
    var weekStart: WeekStart
    var localCurrency: String
    var enableLocalNotifications: Bool
    var exportEmail: String?
    var enableICloudSync: Bool
    var analyticsWindow: AnalyticsWindow
    var morningSummaryTime: DateComponents
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = Settings.singletonID,
        defaultCycleWeeks: Int = 7,
        defaultDuration: Int = 60,
        weekStart: WeekStart = .monday,
        localCurrency: String = "USD",
        enableLocalNotifications: Bool = true,
        exportEmail: String? = nil,
        enableICloudSync: Bool = false,
        analyticsWindow: AnalyticsWindow = .last90,
        morningSummaryTime: DateComponents = DateComponents(hour: 7, minute: 0),
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.defaultCycleWeeks = defaultCycleWeeks
        self.defaultDuration = defaultDuration
        self.weekStart = weekStart
        self.localCurrency = localCurrency
        self.enableLocalNotifications = enableLocalNotifications
        self.exportEmail = exportEmail
        self.enableICloudSync = enableICloudSync
        self.analyticsWindow = analyticsWindow
        self.morningSummaryTime = morningSummaryTime
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    enum WeekStart: String, Codable, CaseIterable, Identifiable {
        case sunday
        case monday

        var id: String { rawValue }
    }

    enum AnalyticsWindow: String, Codable, CaseIterable, Identifiable {
        case last7
        case last30
        case last90
        case ytd

        var id: String { rawValue }

        var days: Int {
            switch self {
            case .last7: return 7
            case .last30: return 30
            case .last90: return 90
            case .ytd:
                let calendar = Calendar.current
                let startOfYear = calendar.date(from: calendar.dateComponents([.year], from: Date())) ?? Date()
                let diff = calendar.dateComponents([.day], from: startOfYear, to: Date())
                return max(diff.day ?? 0, 1)
            }
        }
    }
}
