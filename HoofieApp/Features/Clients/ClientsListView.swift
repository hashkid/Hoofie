import SwiftUI
import SwiftData
import MapKit

struct ClientsListView: View {
    @Query(sort: \Client.name, animation: .default) private var clients: [Client]
    @State private var searchText = ""
    @State private var showingNewClient = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredClients) { client in
                    NavigationLink(destination: ClientDetailView(client: client)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(client.name)
                                .font(.headline)
                            Text(client.addressDisplay)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .searchable(text: $searchText)
            .navigationTitle("Clients")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewClient = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewClient) {
                ClientFormView(client: nil)
            }
        }
    }

    private var filteredClients: [Client] {
        guard !searchText.isEmpty else { return clients }
        return clients.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
}

struct ClientDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var showingEdit = false
    let client: Client

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                contactSection
                horsesSection
                historySection
            }
            .padding(24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(client.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showingEdit = true }
            }
        }
        .sheet(isPresented: $showingEdit) {
            ClientFormView(client: client)
        }
    }

    private var contactSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                if let phone = client.phone {
                    Link(destination: URL(string: "tel://\(phone)")!) {
                        Label(phone, systemImage: "phone")
                    }
                }
                if let email = client.email {
                    Link(destination: URL(string: "mailto:\(email)")!) {
                        Label(email, systemImage: "envelope")
                    }
                }
                if !client.addressDisplay.isEmpty {
                    Label(client.addressDisplay, systemImage: "map")
                        .font(.subheadline)
                }
                Text(client.notes)
                    .font(.body)
            }
        }
    }

    private var horsesSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Horses")
                        .font(Theme.Typography.title2())
                    Spacer()
                    NavigationLink("Add") {
                        HorseFormView(client: client, horse: nil)
                    }
                }
                ForEach(client.horses) { horse in
                    NavigationLink(destination: HorseDetailView(horse: horse)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(horse.name)
                                .font(.headline)
                            if let due = horse.nextDueDate {
                                Text("Next due \(due, style: .date)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
    }

    private var historySection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                Text("History")
                    .font(Theme.Typography.title2())
                if client.appointments.isEmpty {
                    Text("No appointments yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(client.appointments.sorted(by: { $0.startTime > $1.startTime })) { appointment in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(appointment.startTime, style: .date)
                                .font(.headline)
                            Text(appointment.status.displayName)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Divider()
                    }
                }
            }
        }
    }
}

struct ClientFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var name: String
    @State private var phone: String
    @State private var email: String
    @State private var street: String
    @State private var city: String
    @State private var state: String
    @State private var zip: String
    @State private var preferred: Client.PreferredContactMethod
    @State private var notes: String

    var client: Client?

    init(client: Client?) {
        self.client = client
        _name = State(initialValue: client?.name ?? "")
        _phone = State(initialValue: client?.phone ?? "")
        _email = State(initialValue: client?.email ?? "")
        _street = State(initialValue: client?.street ?? "")
        _city = State(initialValue: client?.city ?? "")
        _state = State(initialValue: client?.state ?? "")
        _zip = State(initialValue: client?.zip ?? "")
        _preferred = State(initialValue: client?.preferredContactMethod ?? .text)
        _notes = State(initialValue: client?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Contact") {
                    TextField("Name", text: $name)
                    TextField("Phone", text: $phone)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                    Picker("Preferred", selection: $preferred) {
                        ForEach(Client.PreferredContactMethod.allCases, id: \.self) { method in
                            Text(method.rawValue.capitalized)
                        }
                    }
                }
                Section("Address") {
                    TextField("Street", text: $street)
                    TextField("City", text: $city)
                    TextField("State", text: $state)
                    TextField("ZIP", text: $zip)
                }
                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle(client == nil ? "New Client" : "Edit Client")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        if let client {
            client.name = name
            client.phone = phone
            client.email = email
            client.street = street
            client.city = city
            client.state = state
            client.zip = zip
            client.preferredContactMethod = preferred
            client.notes = notes
            client.updatedAt = Date()
        } else {
            let newClient = Client(
                name: name,
                phone: phone.isEmpty ? nil : phone,
                email: email.isEmpty ? nil : email,
                street: street.isEmpty ? nil : street,
                city: city.isEmpty ? nil : city,
                state: state.isEmpty ? nil : state,
                zip: zip.isEmpty ? nil : zip,
                preferredContactMethod: preferred,
                notes: notes
            )
            context.insert(newClient)
        }
        try? context.save()
    }
}
