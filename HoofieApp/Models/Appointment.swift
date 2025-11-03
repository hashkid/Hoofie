import Foundation
import SwiftData

@Model
final class Appointment {
    @Attribute(.unique) var id: UUID
    @Relationship var client: Client
    @Relationship var horses: [Horse]
    var date: Date
    var startTime: Date
    var durationMinutes: Int
    var status: Status
    var price: Decimal?
    var location: String
    var notes: String
    var createdAt: Date
    var updatedAt: Date

    enum Status: String, Codable, CaseIterable, Identifiable {
        case scheduled
        case completed
        case cancelled
        case noShow

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .scheduled: return "Scheduled"
            case .completed: return "Completed"
            case .cancelled: return "Cancelled"
            case .noShow: return "No-show"
            }
        }
    }

    init(
        id: UUID = UUID(),
        client: Client,
        horses: [Horse] = [],
        date: Date,
        startTime: Date,
        durationMinutes: Int,
        status: Status = .scheduled,
        price: Decimal? = nil,
        location: String,
        notes: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.client = client
        self.horses = horses
        self.date = date
        self.startTime = startTime
        self.durationMinutes = durationMinutes
        self.status = status
        self.price = price
        self.location = location
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var endTime: Date {
        Calendar.current.date(byAdding: .minute, value: durationMinutes, to: startTime) ?? startTime
    }

    var isUpcoming: Bool {
        startTime > Date()
    }
}
