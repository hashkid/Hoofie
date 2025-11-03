import Foundation
import SwiftData
import Observation

@Observable
final class AnalyticsService {
    struct Metrics {
        var appointmentsPerWeek: [WeekBucket]
        var completionRate: Double
        var noShowRate: Double
        var revenueTotal: Decimal
        var revenuePerVisit: Decimal
        var averageCycleLength: Double
        var overdueCount: Int
        var averageOverdueDays: Double
        var clientRetention: Double
        var horsesOnCycle: Double
    }

    struct WeekBucket: Identifiable {
        var id: Date { startDate }
        let startDate: Date
        let endDate: Date
        let count: Int
        let revenue: Decimal
    }

    private(set) var metrics = Metrics(
        appointmentsPerWeek: [],
        completionRate: 0,
        noShowRate: 0,
        revenueTotal: 0,
        revenuePerVisit: 0,
        averageCycleLength: 0,
        overdueCount: 0,
        averageOverdueDays: 0,
        clientRetention: 0,
        horsesOnCycle: 0
    )

    @MainActor
    func refresh(modelContext: ModelContext, window: Settings.AnalyticsWindow? = nil) async {
        let settingsDescriptor = FetchDescriptor<Settings>()
        let appSettings = (try? modelContext.fetch(settingsDescriptor))?.first ?? Settings()
        let window = window ?? appSettings.analyticsWindow

        do {
            let appointmentDescriptor = FetchDescriptor<Appointment>()
            let horseDescriptor = FetchDescriptor<Horse>()
            let appointments = try modelContext.fetch(appointmentDescriptor)
            let horses = try modelContext.fetch(horseDescriptor)
            metrics = computeMetrics(appointments: appointments, horses: horses, window: window)
        } catch {
            print("Analytics refresh error: \(error)")
        }
    }

    private func computeMetrics(appointments: [Appointment], horses: [Horse], window: Settings.AnalyticsWindow) -> Metrics {
        let calendar = Calendar.current
        let now = Date()
        let startDate = calendar.date(byAdding: .day, value: -window.days, to: now) ?? now
        let scopedAppointments = appointments.filter { $0.date >= startDate && $0.date <= now }

        let groupedByWeek = Dictionary(grouping: scopedAppointments) { appointment in
            calendar.dateInterval(of: .weekOfYear, for: appointment.date)?.start ?? startDate
        }

        let weekBuckets: [WeekBucket] = groupedByWeek.map { entry in
            let start = entry.key
            let end = calendar.date(byAdding: .day, value: 6, to: start) ?? start
            let revenue = entry.value.reduce(Decimal(0)) { partial, appointment in
                partial + (appointment.price ?? 0)
            }
            return WeekBucket(startDate: start, endDate: end, count: entry.value.count, revenue: revenue)
        }.sorted { $0.startDate < $1.startDate }

        let total = Double(scopedAppointments.count)
        let completed = Double(scopedAppointments.filter { $0.status == .completed }.count)
        let noShow = Double(scopedAppointments.filter { $0.status == .noShow }.count)

        let revenueTotal = scopedAppointments.reduce(Decimal(0)) { $0 + ($1.price ?? 0) }
        let revenuePerVisit = total > 0 ? revenueTotal / Decimal(total) : 0

        let cycleLengths = horses.compactMap { horse -> Double? in
            let sortedAppointments = horse.appointments.sorted { $0.startTime < $1.startTime }
            guard sortedAppointments.count >= 2 else { return nil }
            let recent = sortedAppointments.suffix(2)
            guard let first = recent.first?.startTime, let last = recent.last?.startTime else { return nil }
            return last.timeIntervalSince(first) / 86400
        }

        let overdueHorses = horses.filter { $0.isOverdue }
        let overdueDays = overdueHorses.compactMap { horse -> Double? in
            guard let due = horse.nextDueDate else { return nil }
            return Date().timeIntervalSince(due) / 86400
        }

        let retainedClients = Dictionary(grouping: scopedAppointments) { $0.client.id }
            .filter { _, value in
                value.filter { appointment in
                    guard appointment.status == .completed else { return false }
                    return appointment.date >= calendar.date(byAdding: .month, value: -6, to: now) ?? now
                }.count >= 2
            }.count

        let activeClients = Set(scopedAppointments.map { $0.client.id }).count
        let horsesOnCycle = horses.count > 0 ? Double(horses.filter { !$0.isOverdue }.count) / Double(horses.count) : 0

        return Metrics(
            appointmentsPerWeek: weekBuckets,
            completionRate: total > 0 ? completed / total : 0,
            noShowRate: total > 0 ? noShow / total : 0,
            revenueTotal: revenueTotal,
            revenuePerVisit: revenuePerVisit,
            averageCycleLength: cycleLengths.average,
            overdueCount: overdueHorses.count,
            averageOverdueDays: overdueDays.average,
            clientRetention: activeClients > 0 ? Double(retainedClients) / Double(activeClients) : 0,
            horsesOnCycle: horsesOnCycle
        )
    }
}

private extension Array where Element == Double {
    var average: Double {
        guard !isEmpty else { return 0 }
        return reduce(0, +) / Double(count)
    }
}

private struct AnalyticsServiceKey: EnvironmentKey {
    static let defaultValue = AnalyticsService()
}

extension EnvironmentValues {
    var analyticsService: AnalyticsService {
        get { self[AnalyticsServiceKey.self] }
        set { self[AnalyticsServiceKey.self] = newValue }
    }
}
