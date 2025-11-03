import SwiftUI
import SwiftData

struct CalendarFeatureView: View {
    @Query(sort: \Appointment.startTime, order: .forward, animation: .smooth) private var appointments: [Appointment]
    @State private var selectedDate = Date()
    @Environment(\.notificationService) private var notificationService

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                CalendarMonthGrid(selectedDate: $selectedDate, appointments: appointments)
                    .padding(.bottom, 16)
                Divider()
                List {
                    ForEach(appointmentsForSelectedDate) { appointment in
                        AppointmentRowView(appointment: appointment)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    notificationService.cancelNotifications(for: appointment)
                                } label: {
                                    Label("Cancel", systemImage: "xmark")
                                }
                            }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle(selectedDate.formatted(date: .complete, time: .omitted))
        }
    }

    private var appointmentsForSelectedDate: [Appointment] {
        appointments.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }
}

struct AppointmentRowView: View {
    let appointment: Appointment

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(appointment.client.name)
                    .font(.headline)
                Spacer()
                Text(appointment.startTime, style: .time)
                    .font(.subheadline)
            }
            Text(appointment.horses.map { $0.name }.joined(separator: ", "))
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(appointment.location)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }
}

struct CalendarMonthGrid: View {
    @Binding var selectedDate: Date
    let appointments: [Appointment]

    private let calendar = Calendar.current

    private var days: [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: selectedDate) else { return [] }
        var dates: [Date] = []
        var current = monthInterval.start
        while current < monthInterval.end {
            dates.append(current)
            current = calendar.date(byAdding: .day, value: 1, to: current) ?? current
        }
        return dates
    }

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
            ForEach(days, id: \.self) { day in
                VStack {
                    Text(day, format: Date.FormatStyle().day())
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(8)
                        .background(background(for: day))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(alignment: .bottom) {
                            if appointmentCount(for: day) > 0 {
                                Capsule()
                                    .fill(Theme.Colors.accentPrimary)
                                    .frame(width: 12, height: 4)
                                    .padding(.bottom, 4)
                            }
                        }
                        .onTapGesture {
                            withAnimation(.spring()) {
                                selectedDate = day
                            }
                        }
                }
                .frame(minHeight: 48)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal)
    }

    private func background(for day: Date) -> some View {
        Group {
            if calendar.isDate(day, inSameDayAs: selectedDate) {
                Theme.Colors.gradientHighlight
            } else if calendar.isDateInToday(day) {
                Color.secondary.opacity(0.2)
            } else {
                Color.clear
            }
        }
    }

    private func appointmentCount(for day: Date) -> Int {
        appointments.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }.count
    }
}
