import SwiftUI
import SwiftData

struct HorsesListView: View {
    @Query(sort: \Horse.name, animation: .default) private var horses: [Horse]
    @State private var filter: Filter = .all
    @State private var showingNewHorse = false

    enum Filter: String, CaseIterable, Identifiable {
        case all
        case due
        case overdue
        case onCycle

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: return "All"
            case .due: return "Due soon"
            case .overdue: return "Overdue"
            case .onCycle: return "On-cycle"
            }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredHorses) { horse in
                    NavigationLink(destination: HorseDetailView(horse: horse)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(horse.name)
                                .font(.headline)
                            Text(horse.client.name)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            if let due = horse.nextDueDate {
                                Text("Next due \(due, style: .date)")
                                    .font(.caption)
                                    .foregroundStyle(horse.isOverdue ? Theme.Colors.danger : .secondary)
                            }
                        }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("Filter", selection: $filter) {
                        ForEach(Filter.allCases) { filter in
                            Text(filter.title).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 280)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewHorse = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationTitle("Horses")
            .sheet(isPresented: $showingNewHorse) {
                HorseFormView(client: nil, horse: nil)
            }
        }
    }

    private var filteredHorses: [Horse] {
        switch filter {
        case .all:
            return horses
        case .due:
            let upcoming = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
            return horses.filter { horse in
                guard let due = horse.nextDueDate else { return false }
                return due <= upcoming && !horse.isOverdue
            }
        case .overdue:
            return horses.filter { $0.isOverdue }
        case .onCycle:
            return horses.filter { !$0.isOverdue }
        }
    }
}

struct HorseDetailView: View {
    @Environment(\.modelContext) private var context
    @State private var showingEdit = false
    let horse: Horse

    private let cycleService = CycleService()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                CardView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Temperament: \(horse.temperament.displayName)")
                        Text("Cycle: every \(horse.cycleWeeks) weeks")
                        if let last = horse.lastServiceDate {
                            Text("Last serviced \(last, style: .date)")
                        }
                        if let next = horse.nextDueDate {
                            Text("Next due \(next, style: .date)")
                                .foregroundStyle(horse.isOverdue ? Theme.Colors.danger : .secondary)
                        }
                        Text(horse.notes)
                            .font(.body)
                    }
                }

                CardView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("History")
                            .font(Theme.Typography.title2())
                        ForEach(horse.appointments.sorted(by: { $0.startTime > $1.startTime })) { appointment in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(appointment.startTime, style: .date)
                                Text(appointment.status.displayName)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Divider()
                        }
                    }
                }
            }
            .padding(24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(horse.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showingEdit = true }
            }
        }
        .sheet(isPresented: $showingEdit) {
            HorseFormView(client: horse.client, horse: horse)
        }
    }
}

struct HorseFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query(sort: \Client.name) private var clients: [Client]

    @State private var name: String
    @State private var breed: String
    @State private var age: String
    @State private var temperament: Horse.Temperament
    @State private var notes: String
    @State private var cycleWeeks: Int
    @State private var lastServiceDate: Date
    @State private var clientSelection: Client?

    let client: Client?
    let horse: Horse?

    init(client: Client?, horse: Horse?) {
        self.client = client
        self.horse = horse
        _name = State(initialValue: horse?.name ?? "")
        _breed = State(initialValue: horse?.breed ?? "")
        _age = State(initialValue: horse.flatMap { $0.age.map(String.init) } ?? "")
        _temperament = State(initialValue: horse?.temperament ?? .steady)
        _notes = State(initialValue: horse?.notes ?? "")
        _cycleWeeks = State(initialValue: horse?.cycleWeeks ?? 7)
        _lastServiceDate = State(initialValue: horse?.lastServiceDate ?? Date())
        _clientSelection = State(initialValue: client ?? horse?.client)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Basics") {
                    TextField("Name", text: $name)
                    TextField("Breed", text: $breed)
                    TextField("Age", text: $age)
                        .keyboardType(.numberPad)
                    Picker("Temperament", selection: $temperament) {
                        ForEach(Horse.Temperament.allCases) { temperament in
                            Text(temperament.displayName).tag(temperament)
                        }
                    }
                }
                Section("Details") {
                    Stepper(value: $cycleWeeks, in: 4...12) {
                        Text("Cycle \(cycleWeeks) weeks")
                    }
                    DatePicker("Last service", selection: $lastServiceDate, displayedComponents: .date)
                    TextField("Notes", text: $notes, axis: .vertical)
                }
                Section("Client") {
                    Picker("Client", selection: $clientSelection) {
                        ForEach(clients) { client in
                            Text(client.name).tag(Optional(client))
                        }
                    }
                }
            }
            .navigationTitle(horse == nil ? "New Horse" : "Edit Horse")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .disabled(name.isEmpty || clientSelection == nil)
                }
            }
        }
    }

    private func save() {
        guard let selectedClient = clientSelection ?? client else { return }
        if let horse {
            horse.name = name
            horse.breed = breed.isEmpty ? nil : breed
            horse.age = Int(age)
            horse.temperament = temperament
            horse.notes = notes
            horse.cycleWeeks = cycleWeeks
            horse.lastServiceDate = lastServiceDate
            horse.client = selectedClient
            horse.updatedAt = Date()
        } else {
            let newHorse = Horse(
                name: name,
                breed: breed.isEmpty ? nil : breed,
                age: Int(age),
                temperament: temperament,
                notes: notes,
                cycleWeeks: cycleWeeks,
                lastServiceDate: lastServiceDate,
                client: selectedClient
            )
            context.insert(newHorse)
        }
        try? context.save()
    }
}
