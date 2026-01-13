//
//  EnhancedProfileView.swift
//  Kindred
//
//  Engaging profile view with child progress and family story
//

import SwiftUI

struct EnhancedProfileView: View {
    @EnvironmentObject var authService: AuthenticationService
    private let mockUser = MockStore.shared.currentUser
    @State private var showingLogoutAlert = false
    @State private var notificationsEnabled = true
    @State private var faceIDEnabled = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                // Family Header
                FamilyHeaderCard()
                    .padding(.horizontal, Theme.spacing)
                
                // Child Progress Dashboard
                if mockUser.userType == .parent, let childInfo = mockUser.childInfo {
                    ChildProgressDashboard(childInfo: childInfo)
                        .padding(.horizontal, Theme.spacing)
                }
                
                // Milestones Timeline
                MilestonesSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Family Achievements
                AchievementsSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Support Network
                SupportNetworkSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Settings
                SettingsSection(
                    notificationsEnabled: $notificationsEnabled,
                    faceIDEnabled: $faceIDEnabled
                )
                .padding(.horizontal, Theme.spacing)
                
                // Logout
                LogoutButton(showingAlert: $showingLogoutAlert)
                    .padding(.horizontal, Theme.spacing)
                    .padding(.bottom, Theme.spacingLarge)
            }
            .padding(.vertical, Theme.spacing)
        }
        .navigationTitle("Family Profile")
        .navigationBarTitleDisplayMode(.large)
        .alert("Logout", isPresented: $showingLogoutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Logout", role: .destructive) {
                authService.logout()
            }
        } message: {
            Text("Are you sure you want to logout?")
        }
    }
}

// MARK: - Family Header Card
struct FamilyHeaderCard: View {
    private let mockUser = MockStore.shared.currentUser
    
    var body: some View {
        VStack(spacing: Theme.spacingLarge) {
            // Parent Info
            HStack(spacing: Theme.spacing) {
                InitialsAvatar(
                    name: mockUser.name,
                    size: 80,
                    backgroundColor: .blue
                )
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(mockUser.name)
                        .font(Theme.title(22))
                        .foregroundColor(Theme.textPrimary)
                    
                    Text(mockUser.email)
                        .font(Theme.body())
                        .foregroundColor(Theme.muted)
                    
                    HStack(spacing: 6) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.pink)
                            .font(Theme.caption())
                        
                        Text("Loving Parent")
                            .font(Theme.caption())
                            .foregroundColor(Theme.muted)
                    }
                }
                
                Spacer()
            }
            
            // Child Info Card
            if let childInfo = mockUser.childInfo {
                HStack(spacing: Theme.spacing) {
                    InitialsAvatar(
                        name: childInfo.name,
                        size: 60,
                        backgroundColor: .green
                    )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(childInfo.name)
                            .font(Theme.headline(18))
                            .foregroundColor(Theme.textPrimary)
                        
                        Text("\(childInfo.age) years old")
                            .font(Theme.body())
                            .foregroundColor(Theme.muted)
                        
                        Text(childInfo.diagnosis)
                            .font(Theme.caption())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue)
                            .cornerRadius(Theme.pillCorner)
                    }
                    
                    Spacer()
                }
                .padding(Theme.spacing)
                .background(Color.green.opacity(0.1))
                .cornerRadius(Theme.buttonCorner)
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
    }
}

// MARK: - Child Progress Dashboard
struct ChildProgressDashboard: View {
    let childInfo: ChildInfo
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundColor(.green)
                
                Text("\(childInfo.name)'s Progress")
                    .font(Theme.headline(20))
                    .foregroundColor(Theme.textPrimary)
            }
            
            // Progress Stats
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.spacing) {
                ProgressStatCard(
                    icon: "calendar.badge.checkmark",
                    value: "24",
                    label: "Sessions",
                    color: .blue,
                    trend: "+3 this month"
                )
                
                ProgressStatCard(
                    icon: "star.fill",
                    value: "15",
                    label: "Milestones",
                    color: .yellow,
                    trend: "+2 this week"
                )
                
                ProgressStatCard(
                    icon: "chart.bar.fill",
                    value: "85%",
                    label: "Progress",
                    color: .green,
                    trend: "+12% growth"
                )
                
                ProgressStatCard(
                    icon: "heart.fill",
                    value: "4.8",
                    label: "Well-being",
                    color: .pink,
                    trend: "Excellent"
                )
            }
        }
    }
}

struct ProgressStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    let trend: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(Theme.title(28))
                .foregroundColor(Theme.textPrimary)
            
            Text(label)
                .font(Theme.caption())
                .foregroundColor(Theme.muted)
            
            Text(trend)
                .font(Theme.caption())
                .foregroundColor(.green)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.green.opacity(0.1))
                .cornerRadius(Theme.pillCorner)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.spacing)
        .background(color.opacity(0.1))
        .cornerRadius(Theme.cardCorner)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Milestones Section
struct MilestonesSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                Image(systemName: "flag.fill")
                    .foregroundColor(.orange)
                
                Text("Recent Milestones")
                    .font(Theme.headline(20))
                    .foregroundColor(Theme.textPrimary)
                
                Spacer()
                
                Button(action: {}) {
                    Text("View All")
                        .font(Theme.caption())
                        .foregroundColor(Theme.accent)
                }
            }
            
            VStack(spacing: Theme.spacing) {
                MilestoneCard(
                    icon: "bubble.left.and.bubble.right.fill",
                    title: "First Two-Word Phrase",
                    date: "Nov 20, 2025",
                    description: "Said 'want water' independently!",
                    color: .blue
                )
                
                MilestoneCard(
                    icon: "hand.raised.fill",
                    title: "Improved Eye Contact",
                    date: "Nov 15, 2025",
                    description: "Maintained eye contact for 5 seconds",
                    color: .green
                )
                
                MilestoneCard(
                    icon: "figure.walk",
                    title: "Social Interaction",
                    date: "Nov 10, 2025",
                    description: "Played with peer for 10 minutes",
                    color: .purple
                )
            }
        }
    }
}

struct MilestoneCard: View {
    let icon: String
    let title: String
    let date: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            // Icon
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title3)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Theme.headline())
                    .foregroundColor(Theme.textPrimary)
                
                Text(description)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
                    .lineLimit(2)
                
                Text(date)
                    .font(Theme.caption())
                    .foregroundColor(color)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.title3)
        }
        .padding(Theme.spacing)
        .cardStyle()
    }
}

// MARK: - Achievements Section
struct AchievementsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                Image(systemName: "trophy.fill")
                    .foregroundColor(.yellow)
                
                Text("Family Achievements")
                    .font(Theme.headline(20))
                    .foregroundColor(Theme.textPrimary)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.spacing) {
                    AchievementBadge(
                        icon: "star.fill",
                        title: "Early Bird",
                        subtitle: "10 sessions",
                        color: .yellow
                    )
                    
                    AchievementBadge(
                        icon: "flame.fill",
                        title: "Consistent",
                        subtitle: "5 week streak",
                        color: .orange
                    )
                    
                    AchievementBadge(
                        icon: "book.fill",
                        title: "Learner",
                        subtitle: "20 articles",
                        color: .blue
                    )
                    
                    AchievementBadge(
                        icon: "heart.fill",
                        title: "Dedicated",
                        subtitle: "3 months",
                        color: .pink
                    )
                }
            }
        }
    }
}

struct AchievementBadge: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.6), color.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 4) {
                Text(title)
                    .font(Theme.body())
                    .foregroundColor(Theme.textPrimary)
                
                Text(subtitle)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
            }
        }
        .frame(width: 120)
        .padding(Theme.spacing)
        .cardStyle()
    }
}

// MARK: - Support Network Section
struct SupportNetworkSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                Image(systemName: "person.3.fill")
                    .foregroundColor(.purple)
                
                Text("Your Support Network")
                    .font(Theme.headline(20))
                    .foregroundColor(Theme.textPrimary)
            }
            
            VStack(spacing: Theme.spacingSmall) {
                SupportMemberRow(
                    name: "Dr. Anjali Mehta",
                    role: "Speech Therapist",
                    sessions: "12 sessions",
                    color: .blue
                )
                
                SupportMemberRow(
                    name: "Rajesh Kumar",
                    role: "Occupational Therapist",
                    sessions: "8 sessions",
                    color: .green
                )
                
                SupportMemberRow(
                    name: "Dr. Priya Desai",
                    role: "Behavioral Therapist",
                    sessions: "4 sessions",
                    color: .purple
                )
            }
        }
    }
}

struct SupportMemberRow: View {
    let name: String
    let role: String
    let sessions: String
    let color: Color
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            InitialsAvatar(name: name, size: 45, backgroundColor: color)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(Theme.body())
                    .foregroundColor(Theme.textPrimary)
                
                Text(role)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
            }
            
            Spacer()
            
            Text(sessions)
                .font(Theme.caption())
                .foregroundColor(color)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(color.opacity(0.1))
                .cornerRadius(Theme.pillCorner)
        }
        .padding(Theme.spacing)
        .background(Color(.systemGray6))
        .cornerRadius(Theme.buttonCorner)
    }
}

// MARK: - Settings Section
struct SettingsSection: View {
    @Binding var notificationsEnabled: Bool
    @Binding var faceIDEnabled: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Settings")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            VStack(spacing: 0) {
                NavigationLink(destination: EditProfileView()) {
                    EnhancedSettingsRow(icon: "person.circle", title: "Edit Profile", showChevron: true)
                }
                
                Divider()
                    .padding(.leading, 50)
                
                Toggle(isOn: $notificationsEnabled) {
                    EnhancedSettingsRow(icon: "bell.fill", title: "Notifications", showChevron: false)
                }
                .padding(.horizontal, Theme.spacing)
                
                Divider()
                    .padding(.leading, 50)
                
                Toggle(isOn: $faceIDEnabled) {
                    EnhancedSettingsRow(icon: "faceid", title: "Face ID", showChevron: false)
                }
                .padding(.horizontal, Theme.spacing)
            }
            .cardStyle()
        }
    }
}

struct EnhancedSettingsRow: View {
    let icon: String
    let title: String
    let showChevron: Bool
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            Image(systemName: icon)
                .foregroundColor(Theme.accent)
                .frame(width: 30)
            
            Text(title)
                .font(Theme.body())
                .foregroundColor(Theme.textPrimary)
            
            Spacer()
            
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
            }
        }
        .padding(Theme.spacing)
        .contentShape(Rectangle())
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        EnhancedProfileView()
    }
}

#Preview("Dark Mode") {
    NavigationStack {
        EnhancedProfileView()
    }
    .preferredColorScheme(.dark)
}
