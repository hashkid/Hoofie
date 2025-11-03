import Foundation

struct CycleService {
    func nextDueDate(for horse: Horse, referenceDate: Date = Date()) -> Date? {
        guard let lastService = horse.lastServiceDate else {
            return Calendar.current.date(byAdding: .weekOfYear, value: horse.cycleWeeks, to: referenceDate)
        }
        return Calendar.current.date(byAdding: .weekOfYear, value: horse.cycleWeeks, to: lastService)
    }

    func markHorseCompleted(_ horse: Horse, on date: Date = Date()) {
        horse.lastServiceDate = date
        horse.updatedAt = Date()
    }

    func updateHorseCycles(for appointment: Appointment, on date: Date = Date()) {
        appointment.horses.forEach { horse in
            markHorseCompleted(horse, on: date)
        }
    }
}
