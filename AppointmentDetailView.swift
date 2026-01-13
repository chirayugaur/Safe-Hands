//
//  AppointmentDetailView.swift
//  Kindred
//
//  Detailed appointment view with actions
//

import SwiftUI

struct AppointmentDetailView: View {
    let appointment: MockAppointment
    @Environment(\.dismiss) var dismiss
    @State private var showCancelAlert = false
    @State private var showRescheduleSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                // Appointment Status Banner
                StatusBanner(status: appointment.status)
                    .padding(.horizontal, Theme.spacing)
                
                // Provider Info
                ProviderInfoCard(providerName: appointment.providerName)
                    .padding(.horizontal, Theme.spacing)
                
                // Appointment Details
                AppointmentDetailsCard(appointment: appointment)
                    .padding(.horizontal, Theme.spacing)
                
                // Session Type
                SessionTypeCard(isRemote: appointment.isRemote)
                    .padding(.horizontal, Theme.spacing)
                
                // Action Buttons
                AppointmentActions(
                    isRemote: appointment.isRemote,
                    onJoinCall: {
                        // Join video call action
                    },
                    onGetDirections: {
                        // Get directions action
                    },
                    onReschedule: {
                        showRescheduleSheet = true
                    },
                    onCancel: {
                        showCancelAlert = true
                    }
                )
                .padding(.horizontal, Theme.spacing)
                .padding(.bottom, Theme.spacingLarge)
            }
        }
        .navigationTitle("Appointment Details")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Cancel Appointment", isPresented: $showCancelAlert) {
            Button("No", role: .cancel) { }
            Button("Yes, Cancel", role: .destructive) {
                dismiss()
            }
        } message: {
            Text("Are you sure you want to cancel this appointment? This action cannot be undone.")
        }
        .sheet(isPresented: $showRescheduleSheet) {
            RescheduleSheet(appointment: appointment)
        }
    }
}

// MARK: - Status Banner
struct StatusBanner: View {
    let status: String
    
    var statusColor: Color {
        switch status.lowercased() {
        case "confirmed": return .green
        case "scheduled": return .blue
        case "completed": return .gray
        default: return .orange
        }
    }
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(statusColor)
            
            Text(status.capitalized)
                .font(Theme.headline())
                .foregroundColor(statusColor)
            
            Spacer()
        }
        .padding(Theme.spacing)
        .background(statusColor.opacity(0.1))
        .cornerRadius(Theme.buttonCorner)
    }
}

// MARK: - Provider Info Card
struct ProviderInfoCard: View {
    let providerName: String
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            InitialsAvatar(
                name: providerName,
                size: 60,
                backgroundColor: .blue
            )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(providerName)
                    .font(Theme.headline(18))
                    .foregroundColor(Theme.textPrimary)
                
                Text("Speech Therapy")
                    .font(Theme.body())
                    .foregroundColor(Theme.muted)
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(Theme.caption())
                    Text("4.8")
                        .font(Theme.caption())
                        .foregroundColor(Theme.textPrimary)
                }
            }
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "message.fill")
                    .foregroundColor(Theme.accent)
                    .font(.title3)
            }
        }
        .padding(Theme.spacing)
        .cardStyle()
    }
}

// MARK: - Appointment Details Card
struct AppointmentDetailsCard: View {
    let appointment: MockAppointment
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Appointment Details")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            VStack(spacing: Theme.spacingSmall) {
                DetailRow(
                    icon: "calendar",
                    label: "Date",
                    value: appointment.date.formatted(date: .long, time: .omitted)
                )
                
                DetailRow(
                    icon: "clock",
                    label: "Time",
                    value: appointment.date.formatted(date: .omitted, time: .shortened)
                )
                
                DetailRow(
                    icon: "stethoscope",
                    label: "Service",
                    value: appointment.serviceType
                )
                
                DetailRow(
                    icon: "indianrupeesign.circle",
                    label: "Fee",
                    value: "₹2,500"
                )
            }
            .padding(Theme.spacing)
            .cardStyle()
        }
    }
}

struct DetailRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(Theme.accent)
                .frame(width: 30)
            
            Text(label)
                .font(Theme.body())
                .foregroundColor(Theme.muted)
            
            Spacer()
            
            Text(value)
                .font(Theme.body())
                .foregroundColor(Theme.textPrimary)
                .fontWeight(.medium)
        }
    }
}

// MARK: - Session Type Card
struct SessionTypeCard: View {
    let isRemote: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Session Type")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            HStack(spacing: Theme.spacing) {
                Image(systemName: isRemote ? "video.fill" : "mappin.circle.fill")
                    .font(.title2)
                    .foregroundColor(isRemote ? .blue : .red)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(isRemote ? "Remote Session" : "In-Person Session")
                        .font(Theme.headline())
                        .foregroundColor(Theme.textPrimary)
                    
                    Text(isRemote ? "Join via video call" : "Visit clinic location")
                        .font(Theme.caption())
                        .foregroundColor(Theme.muted)
                }
                
                Spacer()
            }
            .padding(Theme.spacing)
            .cardStyle()
        }
    }
}

// MARK: - Appointment Actions
struct AppointmentActions: View {
    let isRemote: Bool
    let onJoinCall: () -> Void
    let onGetDirections: () -> Void
    let onReschedule: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        VStack(spacing: Theme.spacing) {
            if isRemote {
                Button(action: onJoinCall) {
                    HStack {
                        Image(systemName: "video.fill")
                        Text("Join Video Call")
                    }
                    .font(Theme.headline())
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(Theme.spacing)
                    .background(Color.green)
                    .cornerRadius(Theme.buttonCorner)
                }
            } else {
                Button(action: onGetDirections) {
                    HStack {
                        Image(systemName: "map.fill")
                        Text("Get Directions")
                    }
                    .font(Theme.headline())
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(Theme.spacing)
                    .background(Color.blue)
                    .cornerRadius(Theme.buttonCorner)
                }
            }
            
            HStack(spacing: Theme.spacing) {
                Button(action: onReschedule) {
                    HStack {
                        Image(systemName: "calendar")
                        Text("Reschedule")
                    }
                    .font(Theme.body())
                    .foregroundColor(Theme.accent)
                    .frame(maxWidth: .infinity)
                    .padding(Theme.spacing)
                    .background(Theme.cardBackground)
                    .cornerRadius(Theme.buttonCorner)
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.buttonCorner)
                            .stroke(Theme.accent, lineWidth: 1)
                    )
                }
                
                Button(action: onCancel) {
                    HStack {
                        Image(systemName: "xmark.circle")
                        Text("Cancel")
                    }
                    .font(Theme.body())
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding(Theme.spacing)
                    .background(Theme.cardBackground)
                    .cornerRadius(Theme.buttonCorner)
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.buttonCorner)
                            .stroke(Color.red, lineWidth: 1)
                    )
                }
            }
        }
    }
}

// MARK: - Reschedule Sheet
struct RescheduleSheet: View {
    let appointment: MockAppointment
    @Environment(\.dismiss) var dismiss
    @State private var selectedDate = Date()
    @State private var selectedTime = "10:00 AM"
    
    let availableTimes = ["9:00 AM", "10:00 AM", "11:00 AM", "2:00 PM", "3:00 PM", "4:00 PM"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Select New Date") {
                    DatePicker("Date", selection: $selectedDate, in: Date()..., displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
                
                Section("Select Time") {
                    Picker("Time", selection: $selectedTime) {
                        ForEach(availableTimes, id: \.self) { time in
                            Text(time).tag(time)
                        }
                    }
                    .pickerStyle(.wheel)
                }
            }
            .navigationTitle("Reschedule Appointment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        AppointmentDetailView(appointment: MockStore.shared.appointments[0])
    }
}
