import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query private var settings: [Settings]

    private var settingsValue: Settings {
        if let existing = settings.first {
            return existing
        }
        let newSettings = Settings()
        context.insert(newSettings)
        return newSettings
    }

    var body: some View {
        NavigationStack {
            Form {
                generalSection
                notificationSection
                dataSection
                privacySection
            }
            .navigationTitle("Settings")
        }
    }

    private var generalSection: some View {
        Section("General") {
            Stepper(value: binding(keyPath: \Settings.defaultCycleWeeks), in: 4...12) {
                Text("Default cycle \(settingsValue.defaultCycleWeeks) weeks")
            }
            Stepper(value: binding(keyPath: \Settings.defaultDuration), in: 30...180, step: 15) {
                Text("Default duration \(settingsValue.defaultDuration) min")
            }
            Picker("Week start", selection: binding(keyPath: \Settings.weekStart)) {
                ForEach(Settings.WeekStart.allCases) { start in
                    Text(start.rawValue.capitalized).tag(start)
                }
            }
            TextField("Currency", text: binding(keyPath: \Settings.localCurrency))
        }
    }

    private var notificationSection: some View {
        Section("Notifications") {
            Toggle("Enable reminders", isOn: binding(keyPath: \Settings.enableLocalNotifications))
            DatePicker("Morning summary", selection: Binding(
                get: {
                    Calendar.current.date(from: settingsValue.morningSummaryTime) ?? Date()
                },
                set: { date in
                    let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                    settingsValue.morningSummaryTime = components
                    settingsValue.updatedAt = Date()
                    try? context.save()
                }
            ), displayedComponents: .hourAndMinute)
        }
    }

    private var dataSection: some View {
        Section("Data") {
            Button("Export Clients CSV") {
                exportClients()
            }
            Button("Export Horses CSV") {
                exportHorses()
            }
            Button("Export Appointments CSV") {
                exportAppointments()
            }
            Button("Reset demo data", role: .destructive) {
                resetDemoData()
            }
        }
    }

    private var privacySection: some View {
        Section("Privacy") {
            Text("All analytics are processed on device. Hoofie never sends data off your iPhone or iPad.")
                .font(.footnote)
        }
    }

    private func binding<Value>(keyPath: ReferenceWritableKeyPath<Settings, Value>) -> Binding<Value> {
        Binding(
            get: { settingsValue[keyPath: keyPath] },
            set: { newValue in
                settingsValue[keyPath: keyPath] = newValue
                settingsValue.updatedAt = Date()
                try? context.save()
            }
        )
    }

    private func exportClients() {
        let exporter = ExportService()
        let clients = (try? context.fetch(FetchDescriptor<Client>())) ?? []
        if let data = try? exporter.exportClientsCSV(clients) {
            print("Exported clients CSV with size: \(data.count) bytes")
        }
    }

    private func exportHorses() {
        let exporter = ExportService()
        let horses = (try? context.fetch(FetchDescriptor<Horse>())) ?? []
        if let data = try? exporter.exportHorsesCSV(horses) {
            print("Exported horses CSV with size: \(data.count) bytes")
        }
    }

    private func exportAppointments() {
        let exporter = ExportService()
        let appointments = (try? context.fetch(FetchDescriptor<Appointment>())) ?? []
        if let data = try? exporter.exportAppointmentsCSV(appointments) {
            print("Exported appointments CSV with size: \(data.count) bytes")
        }
    }

    private func resetDemoData() {
        do {
            try context.delete(model: Appointment.self)
            try context.delete(model: Horse.self)
            try context.delete(model: Client.self)
            try context.save()
        } catch {
            print("Reset error: \(error)")
        }
    }
}

private extension ModelContext {
    func delete<Model: PersistentModel>(model: Model.Type) throws {
        let descriptor = FetchDescriptor<Model>()
        let models = try fetch(descriptor)
        models.forEach { delete($0) }
    }
}
