import SwiftUI
import SwiftData

struct DueSoonListView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]

    var body: some View {
        List {
            ForEach(filteredHorses) { horse in
                HorseDueRow(horse: horse)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Due soon")
    }

    private var filteredHorses: [Horse] {
        let upcoming = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
        return horses.filter { horse in
            guard let due = horse.nextDueDate else { return false }
            return due <= upcoming
        }.sorted { ($0.nextDueDate ?? .distantFuture) < ($1.nextDueDate ?? .distantFuture) }
    }
}

struct DueSoonList: View {
    @Query(sort: \Horse.name) private var horses: [Horse]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(filtered.prefix(3)) { horse in
                HorseDueRow(horse: horse)
                Divider()
                    .background(Theme.Colors.divider)
            }
        }
    }

    private var filtered: [Horse] {
        let upcoming = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
        return horses.filter { horse in
            guard let due = horse.nextDueDate else { return false }
            return due <= upcoming
        }.sorted { ($0.nextDueDate ?? .distantFuture) < ($1.nextDueDate ?? .distantFuture) }
    }
}

struct HorseDueRow: View {
    let horse: Horse

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(horse.name)
                    .font(.headline)
                Text(horse.client.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let nextDueDate = horse.nextDueDate {
                    Text("Due \(nextDueDate, style: .date)")
                        .font(.caption)
                        .foregroundStyle(horse.isOverdue ? Theme.Colors.danger : .secondary)
                }
            }
            Spacer()
            Menu {
                Button("Text client") {}
                Button("Schedule") {}
                Button("Mark done") {}
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
                    .foregroundStyle(Theme.Colors.accentPrimary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct DueSoonListView_Previews: PreviewProvider {
    static var previews: some View {
        DueSoonListView()
            .modelContainer(for: Client.self, inMemory: true)
    }
}
