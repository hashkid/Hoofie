import Foundation
import PDFKit

final class ExportService {
    enum ExportError: Error {
        case encoding
    }

    func exportClientsCSV(_ clients: [Client]) throws -> Data {
        var csv = "Name,Phone,Email,Street,City,State,ZIP,Preferred Contact,Notes\n"
        clients.forEach { client in
            let row = [
                client.name,
                client.phone ?? "",
                client.email ?? "",
                client.street ?? "",
                client.city ?? "",
                client.state ?? "",
                client.zip ?? "",
                client.preferredContactMethod.rawValue.capitalized,
                client.notes.replacingOccurrences(of: "\n", with: " ")
            ].map { "\"\($0)\"" }.joined(separator: ",")
            csv.append(contentsOf: row + "\n")
        }
        guard let data = csv.data(using: .utf8) else { throw ExportError.encoding }
        return data
    }

    func exportHorsesCSV(_ horses: [Horse]) throws -> Data {
        var csv = "Horse,Client,Breed,Age,Temperament,Cycle Weeks,Last Service,Next Due,Notes\n"
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        horses.forEach { horse in
            let row = [
                horse.name,
                horse.client.name,
                horse.breed ?? "",
                horse.age.map { String($0) } ?? "",
                horse.temperament.displayName,
                String(horse.cycleWeeks),
                horse.lastServiceDate.map { formatter.string(from: $0) } ?? "",
                horse.nextDueDate.map { formatter.string(from: $0) } ?? "",
                horse.notes.replacingOccurrences(of: "\n", with: " ")
            ].map { "\"\($0)\"" }.joined(separator: ",")
            csv.append(contentsOf: row + "\n")
        }
        guard let data = csv.data(using: .utf8) else { throw ExportError.encoding }
        return data
    }

    func exportAppointmentsCSV(_ appointments: [Appointment]) throws -> Data {
        var csv = "Date,Client,Horses,Status,Duration,Price,Location,Notes\n"
        let formatter = ISO8601DateFormatter()
        appointments.forEach { appointment in
            let row = [
                formatter.string(from: appointment.startTime),
                appointment.client.name,
                appointment.horses.map { $0.name }.joined(separator: " | "),
                appointment.status.displayName,
                String(appointment.durationMinutes),
                appointment.price.map { "\($0)" } ?? "",
                appointment.location,
                appointment.notes.replacingOccurrences(of: "\n", with: " ")
            ].map { "\"\($0)\"" }.joined(separator: ",")
            csv.append(contentsOf: row + "\n")
        }
        guard let data = csv.data(using: .utf8) else { throw ExportError.encoding }
        return data
    }

    func renderDaySheet(for appointments: [Appointment], date: Date) -> Data? {
        let pdf = PDFDocument()
        let page = PDFPage()
        pdf.insert(page, at: 0)
        return pdf.dataRepresentation()
    }
}
