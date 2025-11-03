import Foundation
import SwiftData

@Model
final class Client {
    @Attribute(.unique) var id: UUID
    var name: String
    var phone: String?
    var email: String?
    var street: String?
    var city: String?
    var state: String?
    var zip: String?
    var preferredContactMethod: PreferredContactMethod
    var notes: String
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Horse.client) var horses: [Horse]
    @Relationship(deleteRule: .cascade, inverse: \Appointment.client) var appointments: [Appointment]

    enum PreferredContactMethod: String, Codable, CaseIterable {
        case phone
        case text
        case email
    }

    init(
        id: UUID = UUID(),
        name: String,
        phone: String? = nil,
        email: String? = nil,
        street: String? = nil,
        city: String? = nil,
        state: String? = nil,
        zip: String? = nil,
        preferredContactMethod: PreferredContactMethod = .text,
        notes: String = "",
        isActive: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.phone = phone
        self.email = email
        self.street = street
        self.city = city
        self.state = state
        self.zip = zip
        self.preferredContactMethod = preferredContactMethod
        self.notes = notes
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.horses = []
        self.appointments = []
    }

    var addressDisplay: String {
        [street, city, state, zip]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }
}
