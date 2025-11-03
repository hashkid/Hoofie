import SwiftUI
import SwiftData

struct AppointmentsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Appointment.startTime, order: .forward, animation: .smooth) private var appointments: [Appointment]
    @State private var showingNewAppointment = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(appointments) { appointment in
                    NavigationLink(destination: AppointmentDetailView(appointment: appointment)) {
                        AppointmentRowView(appointment: appointment)
                    }
                }
            }
            .navigationTitle("Appointments")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewAppointment = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewAppointment) {
                AppointmentFormView(appointment: nil)
            }
        }
    }
}

struct AppointmentDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var showingEdit = false
    @State private var showingCompletion = false
    let appointment: Appointment

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                CardView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(appointment.client.name)
                            .font(.title2)
                        Text(appointment.startTime, style: .date)
                        Text(appointment.startTime, style: .time)
                        Text(appointment.location)
                            .font(.subheadline)
                        Text(appointment.notes)
                    }
                }
                CardView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Horses")
                            .font(Theme.Typography.title2())
                        ForEach(appointment.horses) { horse in
                            Text(horse.name)
                        }
                    }
                }
            }
            .padding(24)
        }
        .navigationTitle("Appointment")
        .toolbar {
            ToolbarItemGroup(placement: .bottomBar) {
                Button("Complete") { showingCompletion = true }
                Button("Edit") { showingEdit = true }
            }
        }
        .sheet(isPresented: $showingEdit) {
            AppointmentFormView(appointment: appointment)
        }
        .sheet(isPresented: $showingCompletion) {
            AppointmentCompletionSheet(appointment: appointment)
        }
    }
}

struct AppointmentFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query(sort: \Client.name) private var clients: [Client]
    @State private var selectedClient: Client?
    @State private var selectedHorses: Set<Horse> = []
    @State private var date = Date()
    @State private var startTime = Date()
    @State private var duration = 60
    @State private var price = ""
    @State private var location = ""
    @State private var notes = ""

    let appointment: Appointment?

    init(appointment: Appointment?) {
        self.appointment = appointment
        _selectedClient = State(initialValue: appointment?.client)
        _selectedHorses = State(initialValue: Set(appointment?.horses ?? []))
        _date = State(initialValue: appointment?.date ?? Date())
        _startTime = State(initialValue: appointment?.startTime ?? Date())
        _duration = State(initialValue: appointment?.durationMinutes ?? 60)
        _price = State(initialValue: appointment?.price.map { "\($0)" } ?? "")
        _location = State(initialValue: appointment?.location ?? "")
        _notes = State(initialValue: appointment?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Client") {
                    Picker("Client", selection: $selectedClient) {
                        ForEach(clients) { client in
                            Text(client.name).tag(Optional(client))
                        }
                    }
                    if let client = selectedClient {
                        HorseSelectionView(horses: client.horses, selection: $selectedHorses)
                    }
                }
                Section("Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                    Stepper(value: $duration, in: 15...180, step: 15) {
                        Text("Duration \(duration) min")
                    }
                    TextField("Price", text: $price)
                        .keyboardType(.decimalPad)
                    TextField("Location", text: $location)
                    TextField("Notes", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle(appointment == nil ? "New Appointment" : "Edit Appointment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .disabled(selectedClient == nil || selectedHorses.isEmpty)
                }
            }
        }
    }

    private func save() {
        guard let selectedClient else { return }
        let selectedHorseArray = Array(selectedHorses)
        let locationValue = location.isEmpty ? selectedClient.addressDisplay : location
        if let appointment {
            appointment.client = selectedClient
            appointment.horses = selectedHorseArray
            appointment.date = date
            appointment.startTime = startTime
            appointment.durationMinutes = duration
            appointment.price = Decimal(string: price)
            appointment.location = locationValue
            appointment.notes = notes
            appointment.updatedAt = Date()
        } else {
            let newAppointment = Appointment(
                client: selectedClient,
                horses: selectedHorseArray,
                date: date,
                startTime: startTime,
                durationMinutes: duration,
                status: .scheduled,
                price: Decimal(string: price),
                location: locationValue,
                notes: notes
            )
            context.insert(newAppointment)
        }
        try? context.save()
    }
}

struct HorseSelectionView: View {
    let horses: [Horse]
    @Binding var selection: Set<Horse>

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(horses) { horse in
                Button {
                    toggle(horse)
                } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(horse.name)
                            if let due = horse.nextDueDate {
                                Text("Due \(due, style: .date)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        if selection.contains(horse) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Theme.Colors.accentPrimary)
                        }
                    }
                }
            }
        }
    }

    private func toggle(_ horse: Horse) {
        if selection.contains(horse) {
            selection.remove(horse)
        } else {
            selection.insert(horse)
        }
    }
}

struct AppointmentCompletionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let appointment: Appointment
    @State private var finalPrice: String
    @State private var completionNotes: String = ""
    private let cycleService = CycleService()

    init(appointment: Appointment) {
        self.appointment = appointment
        _finalPrice = State(initialValue: appointment.price.map { "\($0)" } ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Summary") {
                    Text("Completed \(Date(), style: .date)")
                    TextField("Final price", text: $finalPrice)
                        .keyboardType(.decimalPad)
                    TextField("Notes", text: $completionNotes, axis: .vertical)
                }
            }
            .navigationTitle("Complete appointment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        complete()
                        dismiss()
                    }
                }
            }
        }
    }

    private func complete() {
        appointment.status = .completed
        appointment.price = Decimal(string: finalPrice)
        appointment.updatedAt = Date()
        cycleService.updateHorseCycles(for: appointment, on: Date())
        try? context.save()
    }
}
