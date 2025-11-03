import Foundation
import SwiftData

actor DemoDataSeeder {
    private let seedKey = "com.hoofie.seed"

    func seedIfNeeded(modelContainer: ModelContainer) async {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: seedKey) else { return }

        let context = ModelContext(modelContainer)
        let clients = makeClients()
        clients.forEach { context.insert($0) }

        do {
            try context.save()
            defaults.set(true, forKey: seedKey)
        } catch {
            print("Demo data seed error: \(error)")
        }
    }

    private func makeClients() -> [Client] {
        var clients: [Client] = []
        let names = [
            "Cedar Ridge Stables",
            "Silver Spur Ranch",
            "Oak Hollow Farm",
            "Willow Creek Arena",
            "Sunrise Meadows",
            "Blue Sky Equestrian",
            "Pinecrest Barn",
            "Lone Star Boarding",
            "Whispering Oaks",
            "Riverbend Farm"
        ]

        names.enumerated().forEach { index, name in
            let client = Client(
                name: name,
                phone: "555-010\(index)",
                email: "info\(index)@hoofie.app",
                city: "Austin",
                state: "TX",
                preferredContactMethod: .text,
                notes: "Preferred morning appointments"
            )
            let horses = makeHorses(for: client)
            horses.forEach { horse in
                client.horses.append(horse)
            }
            let appointments = makeAppointments(for: client)
            appointments.forEach { appointment in
                client.appointments.append(appointment)
            }
            clients.append(client)
        }
        return clients
    }

    private func makeHorses(for client: Client) -> [Horse] {
        var horses: [Horse] = []
        let horseNames = ["Scout", "Maverick", "Daisy", "Storm", "Willow", "Cosmo", "Breeze", "Hickory", "Juniper", "Atlas"]
        for idx in 0..<2 {
            let name = horseNames.randomElement() ?? "Scout"
            let cycle = Int.random(in: 6...8)
            let lastService = Calendar.current.date(byAdding: .weekOfYear, value: -cycle, to: Date())
            let horse = Horse(
                name: "\(name) #\(idx+1)",
                breed: "Quarter Horse",
                age: Int.random(in: 4...14),
                temperament: Horse.Temperament.allCases.randomElement() ?? .steady,
                notes: "Shoes reset every \(cycle) weeks",
                cycleWeeks: cycle,
                lastServiceDate: lastService,
                client: client
            )
            horses.append(horse)
        }
        return horses
    }

    private func makeAppointments(for client: Client) -> [Appointment] {
        var appointments: [Appointment] = []
        let now = Date()
        for weekOffset in -2...2 {
            guard let start = Calendar.current.date(byAdding: .weekOfYear, value: weekOffset, to: now) else { continue }
            let startTime = Calendar.current.date(bySettingHour: 9 + weekOffset, minute: 0, second: 0, of: start) ?? start
            let appointment = Appointment(
                client: client,
                horses: Array(client.horses.prefix(2)),
                date: start,
                startTime: startTime,
                durationMinutes: 75,
                status: weekOffset < 0 ? .completed : .scheduled,
                price: Decimal(120 + (weekOffset * 10)),
                location: client.addressDisplay.isEmpty ? "On-site" : client.addressDisplay
            )
            appointments.append(appointment)
        }
        return appointments
    }
}
