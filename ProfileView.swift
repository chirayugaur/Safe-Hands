import SwiftUI

struct ProfileView: View {
    // TODO: Switch back to live data after demo
    // @EnvironmentObject var authService: AuthenticationService
    
    private let mockUser = MockStore.shared.currentUser
    @State private var showingLogoutAlert = false
    @State private var notificationsEnabled = true
    @State private var faceIDEnabled = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.spacingLarge) {
                // Profile Header Card
                ProfileHeaderCard()
                    .padding(.horizontal, Theme.spacing)
                
                // Child Information (for parents)
                if mockUser.userType == .parent, let childInfo = mockUser.childInfo {
                    ChildInfoSection(childInfo: childInfo)
                        .padding(.horizontal, Theme.spacing)
                }
                
                // Account Settings
                AccountSettingsSection(
                    notificationsEnabled: $notificationsEnabled,
                    faceIDEnabled: $faceIDEnabled
                )
                .padding(.horizontal, Theme.spacing)
                
                // App Settings
                AppSettingsSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Logout Button
                LogoutButton(showingAlert: $showingLogoutAlert)
                    .padding(.horizontal, Theme.spacing)
                    .padding(.top, Theme.spacingLarge)
            }
            .padding(.vertical, Theme.spacing)
        }
        .navigationTitle("Profile")
        .alert("Logout", isPresented: $showingLogoutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Logout", role: .destructive) {
                // TODO: Re-enable after demo
                // authService.logout()
            }
        } message: {
            Text("Are you sure you want to logout?")
        }
    }
}

// MARK: - Profile Header Card
struct ProfileHeaderCard: View {
    private let mockUser = MockStore.shared.currentUser
    
    var body: some View {
        VStack(spacing: Theme.spacing) {
            InitialsAvatar(
                name: mockUser.name,
                size: 100,
                backgroundColor: .blue
            )
            
            Text(mockUser.name)
                .font(Theme.title(24))
                .foregroundColor(Theme.textPrimary)
            
            Text(mockUser.email)
                .font(Theme.body())
                .foregroundColor(Theme.muted)
            
            Text(mockUser.userType.rawValue.capitalized)
                .font(Theme.caption())
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(Theme.accent)
                .cornerRadius(Theme.pillCorner)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.spacingLarge)
        .background(.ultraThinMaterial)
        .cornerRadius(Theme.cardCorner)
        .shadow(
            color: Theme.shadow,
            radius: Theme.shadowRadius,
            x: 0,
            y: Theme.shadowOffset.height
        )
    }
}

// MARK: - Child Info Section
struct ChildInfoSection: View {
    let childInfo: ChildInfo
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Child Information")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            VStack(spacing: Theme.spacingSmall) {
                ProfileInfoRow(
                    icon: "person.fill",
                    title: "Child's Name",
                    value: childInfo.name
                )
                
                ProfileInfoRow(
                    icon: "calendar",
                    title: "Age",
                    value: "\(childInfo.age) years"
                )
                
                ProfileInfoRow(
                    icon: "heart.text.square",
                    title: "Diagnosis",
                    value: childInfo.diagnosis
                )
            }
        }
    }
}

struct ProfileInfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            Image(systemName: icon)
                .foregroundColor(Theme.accent)
                .frame(width: 30)
                .font(Theme.body())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
                
                Text(value)
                    .font(Theme.body())
                    .foregroundColor(Theme.textPrimary)
            }
            
            Spacer()
        }
        .padding(Theme.spacing)
        .cardStyle()
    }
}

// MARK: - Account Settings Section
struct AccountSettingsSection: View {
    @Binding var notificationsEnabled: Bool
    @Binding var faceIDEnabled: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Account Settings")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            VStack(spacing: 0) {
                NavigationLink(destination: EditProfileView()) {
                    SettingsRow(icon: "person.circle", title: "Edit Profile", showChevron: true)
                }
                
                Divider()
                    .padding(.leading, 50)
                
                Toggle(isOn: $notificationsEnabled) {
                    SettingsRow(icon: "bell.fill", title: "Notifications", showChevron: false)
                }
                .padding(.horizontal, Theme.spacing)
                
                Divider()
                    .padding(.leading, 50)
                
                Toggle(isOn: $faceIDEnabled) {
                    SettingsRow(icon: "faceid", title: "Face ID / Biometric Login", showChevron: false)
                }
                .padding(.horizontal, Theme.spacing)
            }
            .cardStyle()
        }
    }
}

// MARK: - App Settings Section
struct AppSettingsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("App Settings")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            VStack(spacing: 0) {
                NavigationLink(destination: Text("Help & Support")) {
                    SettingsRow(icon: "questionmark.circle.fill", title: "Help & Support", showChevron: true)
                }
                
                Divider()
                    .padding(.leading, 50)
                
                NavigationLink(destination: Text("About")) {
                    SettingsRow(icon: "info.circle.fill", title: "About Kindred", showChevron: true)
                }
            }
            .cardStyle()
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let showChevron: Bool
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            Image(systemName: icon)
                .foregroundColor(Theme.accent)
                .frame(width: 30)
                .font(Theme.body())
            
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

// MARK: - Logout Button
struct LogoutButton: View {
    @Binding var showingAlert: Bool
    
    var body: some View {
        Button(action: {
            showingAlert = true
        }) {
            HStack(spacing: Theme.spacingSmall) {
                Image(systemName: "arrow.right.square.fill")
                Text("Logout")
            }
            .font(Theme.headline())
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .padding(Theme.spacing)
            .background(Color.red.opacity(0.1))
            .cornerRadius(Theme.buttonCorner)
        }
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    // TODO: Switch back to live data after demo
    // @EnvironmentObject var authService: AuthenticationService
    
    private let mockUser = MockStore.shared.currentUser
    @Environment(\.dismiss) var dismiss
    @State private var name: String = ""
    @State private var childName: String = ""
    @State private var childAge: String = ""
    @State private var childDiagnosis: String = ""
    @State private var isSaving = false
    
    var body: some View {
        Form {
            Section("Personal Information") {
                TextField("Name", text: $name)
            }
            
            if mockUser.userType == .parent {
                Section("Child Information") {
                    TextField("Child's Name", text: $childName)
                    TextField("Age", text: $childAge)
                        .keyboardType(.numberPad)
                    TextField("Diagnosis", text: $childDiagnosis)
                }
            }
            
            Section {
                Button(action: saveProfile) {
                    if isSaving {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Save Changes")
                            .frame(maxWidth: .infinity)
                    }
                }
                .disabled(isSaving)
            }
        }
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            name = mockUser.name
            if let childInfo = mockUser.childInfo {
                childName = childInfo.name
                childAge = "\(childInfo.age)"
                childDiagnosis = childInfo.diagnosis
            }
        }
    }
    
    private func saveProfile() {
        isSaving = true
        
        // TODO: Call NetworkService to update profile after demo
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isSaving = false
            dismiss()
        }
    }
}

// MARK: - Previews
#Preview("Profile View") {
    NavigationStack {
        ProfileView()
    }
}

#Preview("Dark Mode") {
    NavigationStack {
        ProfileView()
    }
    .preferredColorScheme(.dark)
}
