import SwiftUI
import SwiftData

struct DashboardSearchResultsView: View {
    @Environment(\.modelContext) private var modelContext
    let query: String

    @State private var clients: [Client] = []
    @State private var horses: [Horse] = []
    @State private var appointments: [Appointment] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if query.isEmpty {
                Text("Search clients, horses, or appointments")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                resultSection(title: "Clients", results: clients.map { $0.name })
                resultSection(title: "Horses", results: horses.map { $0.name })
                resultSection(title: "Appointments", results: appointments.map { $0.client.name })
            }
        }
        .task(id: query) {
            await performSearch()
        }
    }

    private func resultSection(title: String, results: [String]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            ForEach(results.prefix(3), id: \.self) { result in
                Text(result)
                    .font(.body)
            }
            if results.isEmpty {
                Text("No matches")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func performSearch() async {
        guard !query.isEmpty else {
            clients = []
            horses = []
            appointments = []
            return
        }
        let clientDescriptor = FetchDescriptor<Client>(predicate: #Predicate { client in
            client.name.localizedStandardContains(query)
        })
        let horseDescriptor = FetchDescriptor<Horse>(predicate: #Predicate { horse in
            horse.name.localizedStandardContains(query)
        })
        let appointmentDescriptor = FetchDescriptor<Appointment>(predicate: #Predicate { appointment in
            appointment.client.name.localizedStandardContains(query)
        })

        do {
            clients = try modelContext.fetch(clientDescriptor)
            horses = try modelContext.fetch(horseDescriptor)
            appointments = try modelContext.fetch(appointmentDescriptor)
        } catch {
            print("Search error: \(error)")
        }
    }
}
