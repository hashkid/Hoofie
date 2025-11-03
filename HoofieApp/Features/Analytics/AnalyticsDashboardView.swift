import SwiftUI
import SwiftData

struct AnalyticsDashboardView: View {
    @Environment(\.analyticsService) private var analyticsService
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Appointment.startTime, animation: .default) private var appointments: [Appointment]
    @State private var window: Settings.AnalyticsWindow = .last90

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Picker("Window", selection: $window) {
                        ForEach(Settings.AnalyticsWindow.allCases) { window in
                            Text(window.rawValue.uppercased()).tag(window)
                        }
                    }
                    .pickerStyle(.segmented)

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Completion")
                                .font(Theme.Typography.title2())
                            ProgressView(value: analyticsService.metrics.completionRate)
                            Text("No-show rate: \(analyticsService.metrics.noShowRate.formatted(.percent.precision(.fractionLength(0))))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Revenue")
                                .font(Theme.Typography.title2())
                            Text(analyticsService.metrics.revenueTotal.formatted(.currency(code: "USD")))
                                .font(.title)
                            Text("Per visit: \(analyticsService.metrics.revenuePerVisit.formatted(.currency(code: "USD")))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Cycle health")
                                .font(Theme.Typography.title2())
                            Text("Avg cycle length: \(analyticsService.metrics.averageCycleLength, format: .number.precision(.fractionLength(1))) days")
                            Text("Horses on-cycle: \(analyticsService.metrics.horsesOnCycle.formatted(.percent.precision(.fractionLength(0))))")
                            Text("Overdue: \(analyticsService.metrics.overdueCount)")
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Retention")
                                .font(Theme.Typography.title2())
                            Text("Active clients retained: \(analyticsService.metrics.clientRetention.formatted(.percent.precision(.fractionLength(0))))")
                        }
                    }
                }
                .padding(24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Analytics")
        }
        .task(id: window) {
            await analyticsService.refresh(modelContext: modelContext, window: window)
        }
    }
}
