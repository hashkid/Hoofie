import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.analyticsService) private var analyticsService
    @Query(sort: \Appointment.startTime, order: .forward, animation: .smooth) private var appointments: [Appointment]
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    dashboardHeader
                    kpiSection
                    dueSoonSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
            .background(Color(.systemGroupedBackground))
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always)) {
                DashboardSearchResultsView(query: searchText)
            }
            .navigationTitle("Today")
        }
        .task {
            await analyticsService.refresh(modelContext: modelContext)
        }
    }

    private var todaysAppointments: [Appointment] {
        appointments.filter { Calendar.current.isDate($0.startTime, inSameDayAs: Date()) }
    }

    private var dashboardHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Welcome back")
                .font(Theme.Typography.title2())
            Text("Here’s what’s on deck.")
                .font(Theme.Typography.body())
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var kpiSection: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            KPIView(title: "Today", value: "\(todaysAppointments.count) appts")
            KPIView(title: "On-time", value: analyticsService.metrics.completionRate.formatted(.percent.precision(.fractionLength(0))))
            KPIView(title: "Revenue", value: analyticsService.metrics.revenueTotal.formatted(.currency(code: "USD")))
            KPIView(title: "On-cycle", value: analyticsService.metrics.horsesOnCycle.formatted(.percent.precision(.fractionLength(0))))
        }
    }

    private var dueSoonSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Due soon")
                        .font(Theme.Typography.title2())
                    Spacer()
                    NavigationLink("View all", destination: DueSoonListView())
                        .font(.subheadline)
                }

                DueSoonList()
            }
        }
    }
}

struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView()
            .modelContainer(for: Client.self, inMemory: true)
    }
}
