import Foundation

enum SampleData {
    static let client = Client(
        name: "Cedar Ridge Stables",
        phone: "555-0100",
        email: "hello@cedarridge.com",
        city: "Austin",
        state: "TX",
        preferredContactMethod: .text,
        notes: "Prefers Tuesday mornings"
    )

    static let horse: Horse = {
        let horse = Horse(
            name: "Juniper",
            breed: "Quarter Horse",
            age: 8,
            temperament: .steady,
            notes: "Sensitive front left",
            cycleWeeks: 6,
            lastServiceDate: Calendar.current.date(byAdding: .day, value: -42, to: Date()),
            client: client
        )
        return horse
    }()

    static let appointment: Appointment = {
        let start = Calendar.current.date(bySettingHour: 10, minute: 0, second: 0, of: Date()) ?? Date()
        return Appointment(
            client: client,
            horses: [horse],
            date: Date(),
            startTime: start,
            durationMinutes: 75,
            status: .scheduled,
            price: 150,
            location: "Cedar Ridge Stables"
        )
    }()
}
