//
//  EnhancedAppointmentsView.swift
//  Kindred
//
//  Engaging appointments view with progress tracking and motivation
//

import SwiftUI

struct EnhancedAppointmentsView: View {
    private let mockStore = MockStore.shared
    @State private var selectedView: AppointmentViewType = .calendar
    
    enum AppointmentViewType {
        case calendar, list, progress
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                // Progress Header - Motivational
                ProgressHeaderCard()
                    .padding(.horizontal, Theme.spacing)
                
                // View Switcher
                ViewSwitcher(selectedView: $selectedView)
                    .padding(.horizontal, Theme.spacing)
                
                // Content based on selected view
                switch selectedView {
                case .calendar:
                    CalendarView()
                        .padding(.horizontal, Theme.spacing)
                case .list:
                    AppointmentsList()
                        .padding(.horizontal, Theme.spacing)
                case .progress:
                    ProgressDashboardView()
                        .padding(.horizontal, Theme.spacing)
                }
                
                // Quick Actions
                QuickActionsSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Upcoming Sessions
                UpcomingSessionsSection()
                    .padding(.horizontal, Theme.spacing)
            }
            .padding(.vertical, Theme.spacing)
        }
        .navigationTitle("Your Journey")
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Progress Header Card
struct ProgressHeaderCard: View {
    private let mockStore = MockStore.shared
    
    var body: some View {
        VStack(spacing: Theme.spacing) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("This Month's Progress")
                        .font(Theme.caption())
                        .foregroundColor(Theme.muted)
                    
                    Text("3 Sessions Completed")
                        .font(Theme.title(24))
                        .foregroundColor(Theme.textPrimary)
                    
                    Text("You're doing amazing! 🎉")
                        .font(Theme.body())
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                // Circular Progress
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                        .frame(width: 70, height: 70)
                    
                    Circle()
                        .trim(from: 0, to: 0.75)
                        .stroke(
                            LinearGradient(
                                colors: [.green, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 70, height: 70)
                        .rotationEffect(.degrees(-90))
                    
                    Text("75%")
                        .font(Theme.headline(16))
                        .foregroundColor(Theme.textPrimary)
                }
            }
            
            // Stats Row
            HStack(spacing: Theme.spacing) {
                StatPill(icon: "calendar.badge.checkmark", value: "3", label: "Completed", color: .green)
                StatPill(icon: "calendar.badge.clock", value: "2", label: "Upcoming", color: .blue)
                StatPill(icon: "chart.line.uptrend.xyaxis", value: "+15%", label: "Progress", color: .orange)
            }
        }
        .padding(Theme.spacingLarge)
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(Theme.cardCorner)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .stroke(Color.blue.opacity(0.2), lineWidth: 1)
        )
    }
}

struct StatPill: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title3)
            
            Text(value)
                .font(Theme.headline(16))
                .foregroundColor(Theme.textPrimary)
            
            Text(label)
                .font(Theme.caption())
                .foregroundColor(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.spacingSmall)
        .background(color.opacity(0.1))
        .cornerRadius(Theme.buttonCorner)
    }
}

// MARK: - View Switcher
struct ViewSwitcher: View {
    @Binding var selectedView: EnhancedAppointmentsView.AppointmentViewType
    
    var body: some View {
        HStack(spacing: Theme.spacingSmall) {
            ViewSwitchButton(
                icon: "calendar",
                title: "Calendar",
                isSelected: selectedView == .calendar,
                action: { selectedView = .calendar }
            )
            
            ViewSwitchButton(
                icon: "list.bullet",
                title: "List",
                isSelected: selectedView == .list,
                action: { selectedView = .list }
            )
            
            ViewSwitchButton(
                icon: "chart.bar.fill",
                title: "Progress",
                isSelected: selectedView == .progress,
                action: { selectedView = .progress }
            )
        }
        .padding(4)
        .background(Color(.systemGray6))
        .cornerRadius(Theme.buttonCorner)
    }
}

struct ViewSwitchButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(Theme.caption())
            }
            .foregroundColor(isSelected ? .white : Theme.textPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Theme.accent : Color.clear)
            .cornerRadius(Theme.buttonCorner - 2)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Calendar View
struct CalendarView: View {
    @State private var selectedDate = Date()
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("November 2025")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            // Simple calendar grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 12) {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(Theme.caption())
                        .foregroundColor(Theme.muted)
                        .frame(maxWidth: .infinity)
                }
                
                ForEach(1...30, id: \.self) { day in
                    CalendarDayCell(day: day, hasAppointment: [26, 28, 30].contains(day))
                }
            }
        }
        .padding(Theme.spacing)
        .cardStyle()
    }
}

struct CalendarDayCell: View {
    let day: Int
    let hasAppointment: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(hasAppointment ? Theme.accent.opacity(0.2) : Color.clear)
                .frame(width: 40, height: 40)
            
            VStack(spacing: 2) {
                Text("\(day)")
                    .font(Theme.body(14))
                    .foregroundColor(hasAppointment ? Theme.accent : Theme.textPrimary)
                
                if hasAppointment {
                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 4, height: 4)
                }
            }
        }
    }
}

// MARK: - Appointments List
struct AppointmentsList: View {
    private let mockStore = MockStore.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            ForEach(mockStore.appointments) { appointment in
                NavigationLink(destination: AppointmentDetailView(appointment: appointment)) {
                    CompactAppointmentCard(appointment: appointment)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct CompactAppointmentCard: View {
    let appointment: MockAppointment
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            // Date Badge
            VStack(spacing: 2) {
                Text(appointment.date.formatted(.dateTime.month(.abbreviated)))
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
                
                Text(appointment.date.formatted(.dateTime.day()))
                    .font(Theme.headline(24))
                    .foregroundColor(Theme.accent)
            }
            .frame(width: 60)
            .padding(.vertical, Theme.spacingSmall)
            .background(Theme.accent.opacity(0.1))
            .cornerRadius(Theme.buttonCorner)
            
            // Appointment Info
            VStack(alignment: .leading, spacing: 4) {
                Text(appointment.providerName)
                    .font(Theme.headline())
                    .foregroundColor(Theme.textPrimary)
                
                Text(appointment.serviceType)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
                
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(Theme.caption())
                    Text(appointment.date.formatted(.dateTime.hour().minute()))
                        .font(Theme.caption())
                }
                .foregroundColor(Theme.muted)
            }
            
            Spacer()
            
            // Status Indicator
            Image(systemName: appointment.isRemote ? "video.fill" : "mappin.circle.fill")
                .foregroundColor(appointment.isRemote ? .blue : .red)
                .font(.title3)
        }
        .padding(Theme.spacing)
        .cardStyle()
    }
}

// MARK: - Progress Dashboard View
struct ProgressDashboardView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingLarge) {
            // Monthly Progress Chart
            VStack(alignment: .leading, spacing: Theme.spacing) {
                Text("Monthly Sessions")
                    .font(Theme.headline(20))
                    .foregroundColor(Theme.textPrimary)
                
                HStack(alignment: .bottom, spacing: 12) {
                    ForEach(["Jan", "Feb", "Mar", "Apr", "May", "Jun"], id: \.self) { month in
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(height: CGFloat.random(in: 40...100))
                            
                            Text(month)
                                .font(Theme.caption())
                                .foregroundColor(Theme.muted)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 120)
            }
            .padding(Theme.spacing)
            .cardStyle()
            
            // Milestones
            VStack(alignment: .leading, spacing: Theme.spacing) {
                Text("Milestones Achieved")
                    .font(Theme.headline(20))
                    .foregroundColor(Theme.textPrimary)
                
                MilestoneRow(icon: "star.fill", title: "First Session Completed", date: "Oct 15", color: .yellow)
                MilestoneRow(icon: "flame.fill", title: "5 Sessions Streak", date: "Nov 10", color: .orange)
                MilestoneRow(icon: "trophy.fill", title: "10 Sessions Milestone", date: "Nov 20", color: .purple)
            }
            .padding(Theme.spacing)
            .cardStyle()
        }
    }
}

struct MilestoneRow: View {
    let icon: String
    let title: String
    let date: String
    let color: Color
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title2)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.2))
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.body())
                    .foregroundColor(Theme.textPrimary)
                
                Text(date)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        }
    }
}

// MARK: - Quick Actions Section
struct QuickActionsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Quick Actions")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            HStack(spacing: Theme.spacing) {
                AppointmentActionCard(icon: "calendar.badge.plus", title: "Book New", color: .blue)
                AppointmentActionCard(icon: "doc.text.fill", title: "Session Notes", color: .green)
                AppointmentActionCard(icon: "chart.line.uptrend.xyaxis", title: "View Progress", color: .purple)
            }
        }
    }
}

struct AppointmentActionCard: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(Theme.caption())
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.spacing)
        .background(color.opacity(0.1))
        .cornerRadius(Theme.buttonCorner)
    }
}

// MARK: - Upcoming Sessions Section
struct UpcomingSessionsSection: View {
    private let mockStore = MockStore.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                Text("Next Session")
                    .font(Theme.headline(20))
                    .foregroundColor(Theme.textPrimary)
                
                Spacer()
                
                Text("Prepare Now")
                    .font(Theme.caption())
                    .foregroundColor(Theme.accent)
            }
            
            if let nextAppointment = mockStore.appointments.first {
                NextSessionCard(appointment: nextAppointment)
            }
        }
    }
}

struct NextSessionCard: View {
    let appointment: MockAppointment
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                InitialsAvatar(name: appointment.providerName, size: 50, backgroundColor: .blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(appointment.providerName)
                        .font(Theme.headline())
                        .foregroundColor(Theme.textPrimary)
                    
                    Text(appointment.serviceType)
                        .font(Theme.caption())
                        .foregroundColor(Theme.muted)
                }
                
                Spacer()
            }
            
            Divider()
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(appointment.date.formatted(date: .long, time: .omitted))
                        .font(Theme.body())
                        .foregroundColor(Theme.textPrimary)
                    
                    Text(appointment.date.formatted(date: .omitted, time: .shortened))
                        .font(Theme.caption())
                        .foregroundColor(Theme.muted)
                }
                
                Spacer()
                
                Button(action: {}) {
                    HStack {
                        Image(systemName: appointment.isRemote ? "video.fill" : "map.fill")
                        Text(appointment.isRemote ? "Join Call" : "Directions")
                    }
                    .font(Theme.body())
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(appointment.isRemote ? Color.green : Color.blue)
                    .cornerRadius(Theme.buttonCorner)
                }
            }
            
            // Preparation Checklist
            VStack(alignment: .leading, spacing: 8) {
                Text("Preparation Checklist")
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
                
                ChecklistItem(text: "Review last session notes", isChecked: true)
                ChecklistItem(text: "Prepare questions for therapist", isChecked: false)
                ChecklistItem(text: "Test video connection", isChecked: appointment.isRemote)
            }
        }
        .padding(Theme.spacingLarge)
        .background(
            LinearGradient(
                colors: [Color.green.opacity(0.1), Color.blue.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(Theme.cardCorner)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .stroke(Color.green.opacity(0.3), lineWidth: 1)
        )
    }
}

struct ChecklistItem: View {
    let text: String
    let isChecked: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isChecked ? .green : .gray)
            
            Text(text)
                .font(Theme.caption())
                .foregroundColor(isChecked ? Theme.muted : Theme.textPrimary)
                .strikethrough(isChecked)
        }
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        EnhancedAppointmentsView()
    }
}

#Preview("Dark Mode") {
    NavigationStack {
        EnhancedAppointmentsView()
    }
    .preferredColorScheme(.dark)
}
