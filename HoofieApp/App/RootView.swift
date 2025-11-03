import SwiftUI
import SwiftData

struct RootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var selectedTab: Tab = .dashboard
    @State private var showOnboarding = false
    @Environment(\.analyticsService) private var analyticsService
    @Environment(\.notificationService) private var notificationService
    @Environment(\.modelContext) private var modelContext

    enum Tab: Hashable {
        case dashboard
        case calendar
        case clients
        case horses
        case analytics
        case settings
        case appointments
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tabItem { Label("Home", systemImage: "house.fill") }
                    .tag(Tab.dashboard)
                CalendarFeatureView()
                    .tabItem { Label("Calendar", systemImage: "calendar") }
                    .tag(Tab.calendar)
                ClientsListView()
                    .tabItem { Label("Clients", systemImage: "person.2.fill") }
                    .tag(Tab.clients)
                HorsesListView()
                    .tabItem { Label("Horses", systemImage: "hare.fill") }
                    .tag(Tab.horses)
                AppointmentsView()
                    .tabItem { Label("Appointments", systemImage: "checklist") }
                    .tag(Tab.appointments)
                AnalyticsDashboardView()
                    .tabItem { Label("Analytics", systemImage: "chart.bar.xaxis") }
                    .tag(Tab.analytics)
                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gear") }
                    .tag(Tab.settings)
            }
            .tint(Theme.Colors.accentPrimary)
            .task {
                await analyticsService.refresh(modelContext: modelContext)
            }

            QuickAddMenu(selectedTab: $selectedTab)
                .padding(24)
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingFlowView(isPresented: $showOnboarding)
        }
        .task {
            if !hasCompletedOnboarding {
                showOnboarding = true
            }
            await notificationService.prepare()
        }
    }
}
