import SwiftUI

struct HomeView: View {
    // TODO: Switch back to live data after demo
    // @StateObject private var providerViewModel = ProviderViewModel()
    // @StateObject private var appointmentViewModel = AppointmentViewModel()
    // @StateObject private var resourceViewModel = ResourceViewModel()
    
    private let mockStore = MockStore.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                // Profile Header
                ProfileHeaderSection()
                
                // Search Bar (non-functional for demo)
                SearchBarPlaceholder()
                    .padding(.horizontal, Theme.spacing)
                
                // Quick Actions
                QuickActionsRow()
                    .padding(.horizontal, Theme.spacing)
                
                // Featured Providers
                FeaturedProvidersSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Latest Resources
                LatestResourcesSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Upcoming Appointments
                UpcomingAppointmentsSection()
                    .padding(.horizontal, Theme.spacing)
            }
            .padding(.vertical, Theme.spacing)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {}) {
                    Image(systemName: "bell.fill")
                        .foregroundColor(.primary)
                }
            }
        }
        // TODO: Re-enable after demo
        // .onAppear {
        //     if providerViewModel.providers.isEmpty {
        //         providerViewModel.fetchProviders()
        //     }
        //     if appointmentViewModel.appointments.isEmpty {
        //         appointmentViewModel.fetchAppointments()
        //     }
        //     if resourceViewModel.featuredResources.isEmpty {
        //         resourceViewModel.loadFeaturedResources()
        //     }
        // }
        // .refreshable {
        //     providerViewModel.refreshProviders()
        //     appointmentViewModel.refreshAppointments()
        //     resourceViewModel.loadFeaturedResources()
        // }
    }
}

// MARK: - Profile Header Section
struct ProfileHeaderSection: View {
    private let mockUser = MockStore.shared.currentUser
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            InitialsAvatar(
                name: mockUser.name,
                size: 60,
                backgroundColor: .blue
            )
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome, \(mockUser.name.components(separatedBy: " ").first ?? mockUser.name)")
                    .font(Theme.title(24))
                    .foregroundColor(Theme.textPrimary)
                
                if mockUser.userType == .parent, let childInfo = mockUser.childInfo {
                    Text("Managing care for \(childInfo.name)")
                        .font(Theme.body(14))
                        .foregroundColor(Theme.muted)
                } else {
                    Text("Supporting families")
                        .font(Theme.body(14))
                        .foregroundColor(Theme.muted)
                }
            }
            
            Spacer()
        }
        .padding(Theme.spacing)
    }
}

// MARK: - Search Bar Placeholder
struct SearchBarPlaceholder: View {
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            Text("Search providers, resources...")
                .font(Theme.body())
                .foregroundColor(.gray)
            
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Quick Actions Row
struct QuickActionsRow: View {
    var body: some View {
        HStack(spacing: Theme.spacing) {
            QuickActionButton(
                title: "Find Provider",
                systemImage: "magnifyingglass",
                color: .blue
            )
            
            QuickActionButton(
                title: "Book Session",
                systemImage: "calendar.badge.plus",
                color: .green
            )
            
            QuickActionButton(
                title: "Resources",
                systemImage: "book.fill",
                color: .orange
            )
        }
    }
}

struct QuickActionButton: View {
    var title: String
    var systemImage: String
    var color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 64, height: 64)
                
                Image(systemName: systemImage)
                    .font(.system(size: 24))
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(Theme.caption())
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Featured Providers Section
struct FeaturedProvidersSection: View {
    private let mockStore = MockStore.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Featured Providers")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.spacing) {
                    ForEach(mockStore.providers.prefix(5)) { provider in
                        NavigationLink(destination: ProviderDetailView(provider: provider)) {
                            ProviderCard(provider: provider)
                                .frame(width: 300)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

// MARK: - Latest Resources Section
struct LatestResourcesSection: View {
    private let mockStore = MockStore.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Latest Resources")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.spacing) {
                    ForEach(mockStore.resources.prefix(5)) { resource in
                        NavigationLink(destination: ResourceDetailView(resource: resource)) {
                            ResourceCard(resource: resource)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

// MARK: - Upcoming Appointments Section
struct UpcomingAppointmentsSection: View {
    private let mockStore = MockStore.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Upcoming Appointments")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            if mockStore.appointments.isEmpty {
                VStack(spacing: 10) {
                    Text("No upcoming appointments")
                        .font(Theme.body())
                        .foregroundColor(Theme.muted)
                    
                    Text("Find a Provider")
                        .font(Theme.body())
                        .foregroundColor(Theme.accent)
                }
                .padding()
            } else {
                VStack(spacing: Theme.spacing) {
                    ForEach(mockStore.appointments.prefix(3)) { appointment in
                        NavigationLink(destination: AppointmentDetailView(appointment: appointment)) {
                            AppointmentCard(appointment: appointment)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

// MARK: - Previews
#Preview("Home View") {
    NavigationStack {
        HomeView()
    }
}

#Preview("Dark Mode") {
    NavigationStack {
        HomeView()
    }
    .preferredColorScheme(.dark)
}