//
//  AppointmentCard.swift
//  Kindred
//
//  Appointment card component displaying session details
//

import SwiftUI

struct AppointmentCard: View {
    let appointment: MockAppointment
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            // Left side - Appointment details
            VStack(alignment: .leading, spacing: 6) {
                Text(appointment.providerName)
                    .font(Theme.headline(15))
                    .foregroundColor(Theme.textPrimary)
                
                Text(appointment.serviceType)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
                    .lineLimit(1)
                
                // Date and time
                HStack(spacing: 8) {
                    Label(
                        appointment.date.formatted(date: .abbreviated, time: .omitted),
                        systemImage: "calendar"
                    )
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
                    
                    Label(
                        appointment.date.formatted(date: .omitted, time: .shortened),
                        systemImage: "clock"
                    )
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
                }
                
                // Session type pill
                HStack(spacing: 4) {
                    Image(systemName: appointment.isRemote ? "video.fill" : "mappin.circle.fill")
                        .font(Theme.caption())
                    
                    Text(appointment.isRemote ? "Remote" : "In-person")
                        .font(Theme.caption())
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(appointment.isRemote ? Color.blue : Color.red)
                .cornerRadius(Theme.pillCorner)
            }
            
            Spacer()
            
            // Right side - Details button
            Button(action: {}) {
                Text("Details")
                    .font(Theme.caption())
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Theme.accent)
                    .cornerRadius(Theme.buttonCorner)
            }
            .buttonStyle(.plain)
        }
        .padding(Theme.spacing)
        .cardStyle()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Appointment with \(appointment.providerName) on \(appointment.date.formatted(date: .abbreviated, time: .shortened))")
        .accessibilityHint("Tap to view appointment details")
    }
}

// MARK: - Previews
#Preview("Remote Appointment") {
    AppointmentCard(appointment: MockStore.shared.appointments[0])
        .padding()
}

#Preview("In-Person Appointment") {
    AppointmentCard(appointment: MockStore.shared.appointments[1])
        .padding()
}

#Preview("Multiple Appointments") {
    ScrollView {
        VStack(spacing: Theme.spacing) {
            ForEach(MockStore.shared.appointments) { appointment in
                AppointmentCard(appointment: appointment)
            }
        }
        .padding()
    }
}

#Preview("Dark Mode") {
    VStack(spacing: Theme.spacing) {
        AppointmentCard(appointment: MockStore.shared.appointments[0])
        AppointmentCard(appointment: MockStore.shared.appointments[1])
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("Large Text") {
    AppointmentCard(appointment: MockStore.shared.appointments[0])
        .padding()
        .environment(\.sizeCategory, .accessibilityExtraExtraLarge)
}
