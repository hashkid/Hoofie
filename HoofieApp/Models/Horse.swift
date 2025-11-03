import Foundation
import SwiftData

@Model
final class Horse {
    @Attribute(.unique) var id: UUID
    var name: String
    var breed: String?
    var age: Int?
    var temperament: Temperament
    var notes: String
    var cycleWeeks: Int
    var lastServiceDate: Date?
    var createdAt: Date
    var updatedAt: Date

    @Relationship var client: Client
    @Relationship(inverse: \Appointment.horses) var appointments: [Appointment]

    enum Temperament: String, Codable, CaseIterable, Identifiable {
        case calm
        case steady
        case spirited
        case anxious

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .calm: return "Calm"
            case .steady: return "Steady"
            case .spirited: return "Spirited"
            case .anxious: return "Anxious"
            }
        }
    }

    init(
        id: UUID = UUID(),
        name: String,
        breed: String? = nil,
        age: Int? = nil,
        temperament: Temperament = .steady,
        notes: String = "",
        cycleWeeks: Int = 7,
        lastServiceDate: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        client: Client
    ) {
        self.id = id
        self.name = name
        self.breed = breed
        self.age = age
        self.temperament = temperament
        self.notes = notes
        self.cycleWeeks = cycleWeeks
        self.lastServiceDate = lastServiceDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.client = client
        self.appointments = []
    }

    var nextDueDate: Date? {
        guard let lastServiceDate else { return nil }
        return Calendar.current.date(byAdding: .day, value: cycleWeeks * 7, to: lastServiceDate)
    }

    var isOverdue: Bool {
        guard let nextDueDate else { return false }
        return nextDueDate < Date()
    }
}
