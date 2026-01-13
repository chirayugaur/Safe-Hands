import SwiftUI

struct AppointmentsView: View {
    @StateObject private var viewModel = AppointmentViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack {
                // Custom segmented control
                HStack {
                    SegmentButton(title: "Upcoming", isSelected: selectedTab == 0) {
                        selectedTab = 0
                    }
                    
                    SegmentButton(title: "Past", isSelected: selectedTab == 1) {
                        selectedTab = 1
                    }
                    
                    SegmentButton(title: "Requests", isSelected: selectedTab == 2) {
                        selectedTab = 2
                    }
                }
                .padding()
                
                // Tab content
                TabView(selection: $selectedTab) {
                    UpcomingAppointmentsView(viewModel: viewModel)
                        .tag(0)
                    
                    PastAppointmentsView(viewModel: viewModel)
                        .tag(1)
                    
                    RequestsAppointmentsView(viewModel: viewModel)
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .navigationTitle("Appointments")
            .onAppear {
                if viewModel.appointments.isEmpty {
                    viewModel.fetchAppointments()
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "plus")
                            .foregroundColor(.primary)
                    }
                }
            }
        }
    }
}

struct SegmentButton: View {
    var title: String
    var isSelected: Bool
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(isSelected ? Color.blue : Color.clear)
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct UpcomingAppointmentsView: View {
    @ObservedObject var viewModel: AppointmentViewModel
    
    var body: some View {
        ScrollView {
            if viewModel.isLoading {
                ProgressView("Loading appointments...")
                    .padding()
            } else if viewModel.upcomingAppointments.isEmpty {
                VStack(spacing: 15) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("No upcoming appointments")
                        .font(.headline)
                    Text("Book a session with a provider")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
            } else {
                VStack(spacing: 15) {
                    ForEach(viewModel.upcomingAppointments) { appointmentResponse in
                        DetailedAppointmentCard(
                            appointmentResponse: appointmentResponse,
                            onCancel: {
                                viewModel.cancelAppointment(appointmentId: appointmentResponse.appointment.id)
                            }
                        )
                    }
                }
                .padding()
            }
        }
        .refreshable {
            viewModel.refreshAppointments()
        }
    }
}

struct PastAppointmentsView: View {
    @ObservedObject var viewModel: AppointmentViewModel
    
    var body: some View {
        ScrollView {
            if viewModel.isLoading {
                ProgressView("Loading appointments...")
                    .padding()
            } else if viewModel.pastAppointments.isEmpty {
                VStack(spacing: 15) {
                    Image(systemName: "calendar.badge.checkmark")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("No past appointments")
                        .font(.headline)
                }
                .padding()
            } else {
                VStack(spacing: 15) {
                    ForEach(viewModel.pastAppointments) { appointmentResponse in
                        DetailedAppointmentCard(
                            appointmentResponse: appointmentResponse,
                            onCancel: nil
                        )
                    }
                }
                .padding()
            }
        }
        .refreshable {
            viewModel.refreshAppointments()
        }
    }
}

struct RequestsAppointmentsView: View {
    @ObservedObject var viewModel: AppointmentViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 15) {
                Text("Requests feature coming soon")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
            }
        }
    }
}

struct DetailedAppointmentCard: View {
    let appointmentResponse: AppointmentResponse
    let onCancel: (() -> Void)?
    
    private var providerName: String {
        appointmentResponse.provider.name
    }
    
    private var serviceType: String {
        appointmentResponse.appointment.serviceType
    }
    
    private var date: Date {
        parseDate(appointmentResponse.appointment.appointmentDate) ?? Date()
    }
    
    private var duration: Int {
        appointmentResponse.appointment.durationMinutes
    }
    
    private var isRemote: Bool {
        appointmentResponse.appointment.isRemote
    }
    
    private var status: AppointmentStatus {
        AppointmentStatus(rawValue: appointmentResponse.appointment.status) ?? .scheduled
    }
    
    private func parseDate(_ dateString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: dateString) ?? ISO8601DateFormatter().date(from: dateString)
    }
    
    var statusColor: Color {
        switch status {
        case .scheduled:
            return .orange
        case .confirmed:
            return .blue
        case .completed:
            return .green
        case .cancelled:
            return .red
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            // Header with status
            HStack {
                Text(status.rawValue.capitalized)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(statusColor.opacity(0.2))
                    .foregroundColor(statusColor)
                    .cornerRadius(15)
                
                Spacer()
                
                if status == .scheduled || status == .confirmed {
                    Button(action: {
                        onCancel?()
                    }) {
                        Image(systemName: "calendar.badge.minus")
                            .foregroundColor(.red)
                    }
                }
            }
            
            // Provider info
            HStack(spacing: 15) {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.gray)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(providerName)
                        .font(.headline)
                    
                    Text(serviceType)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Divider()
            
            // Appointment details
            VStack(spacing: 10) {
                HStack {
                    Image(systemName: "calendar")
                        .frame(width: 20)
                    
                    Text(date, style: .date)
                        .font(.subheadline)
                    
                    Spacer()
                }
                
                HStack {
                    Image(systemName: "clock")
                        .frame(width: 20)
                    
                    Text(date, style: .time)
                        .font(.subheadline)
                    
                    Text("(\(duration) min)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
                
                HStack {
                    Image(systemName: isRemote ? "video.fill" : "mappin.circle.fill")
                        .frame(width: 20)
                        .foregroundColor(isRemote ? .blue : .red)
                    
                    Text(isRemote ? "Remote Session" : "In-person")
                        .font(.subheadline)
                    
                    Spacer()
                }
            }
            
            // Action buttons
            if status == .confirmed {
                HStack {
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "video.fill")
                            Text("Join")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(isRemote ? Color.blue : Color.gray.opacity(0.3))
                        .foregroundColor(isRemote ? .white : .gray)
                        .cornerRadius(10)
                    }
                    .disabled(!isRemote)
                    
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "arrow.triangle.swap")
                            Text("Reschedule")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
            } else if status == .completed {
                Button(action: {}) {
                    HStack {
                        Image(systemName: "star.fill")
                        Text("Leave Review")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            } else if status == .scheduled {
                HStack {
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Accept")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                            Text("Decline")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    AppointmentsView()
}