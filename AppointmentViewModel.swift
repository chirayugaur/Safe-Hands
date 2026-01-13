import Foundation
import Combine

final class AppointmentViewModel: ObservableObject {
    @Published var appointments: [AppointmentResponse] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let mockService = MockDataService.shared

    var upcomingAppointments: [AppointmentResponse] {
        appointments
            .filter { ["scheduled", "confirmed"].contains($0.appointment.status) }
            .sorted { parseDate($0.appointment.appointmentDate) ?? Date() <
                      parseDate($1.appointment.appointmentDate) ?? Date() }
    }

    var pastAppointments: [AppointmentResponse] {
        appointments
            .filter { ["completed", "cancelled"].contains($0.appointment.status) }
            .sorted { parseDate($0.appointment.appointmentDate) ?? Date() >
                      parseDate($1.appointment.appointmentDate) ?? Date() }
    }

    func fetchAppointments() {
        isLoading = true
        errorMessage = nil

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            guard let self = self else { return }
            self.appointments = self.mockService.getAppointments()
            self.isLoading = false
        }
    }

    func createAppointment(providerId: String, serviceType: String, appointmentDate: Date, durationMinutes: Int, isRemote: Bool, notes: String?) {
        isLoading = true
        errorMessage = nil
        successMessage = nil

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            guard let self = self else { return }
            let response = self.mockService.createAppointment(
                providerId: providerId,
                serviceType: serviceType,
                appointmentDate: appointmentDate,
                durationMinutes: durationMinutes,
                isRemote: isRemote,
                notes: notes
            )
            self.successMessage = response.message
            self.isLoading = false
            self.fetchAppointments()
        }
    }

    func cancelAppointment(appointmentId: String) {
        isLoading = true
        errorMessage = nil

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            guard let self = self else { return }
            let response = self.mockService.cancelAppointment(id: appointmentId)
            self.successMessage = response.message
            self.isLoading = false
            self.fetchAppointments()
        }
    }

    func refreshAppointments() {
        fetchAppointments()
    }

    private func parseDate(_ string: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: string) ?? ISO8601DateFormatter().date(from: string)
    }
}

