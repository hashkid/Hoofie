import SwiftUI
import SwiftData

@main
struct HoofieApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var seeder = DemoDataSeeder()
    @State private var notificationService = NotificationService()
    @State private var analyticsService = AnalyticsService()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Client.self,
            Horse.self,
            Appointment.self,
            TemplateMessage.self,
            Settings.self
        ])

        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Failed to create model container: \(error.localizedDescription)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(sharedModelContainer)
                .environment(notificationService)
                .environment(analyticsService)
                .task {
                    await seeder.seedIfNeeded(modelContainer: sharedModelContainer)
                }
        }
    }
}
