import Foundation
import SwiftUI
import Combine

class UserViewModel: ObservableObject {
    @Published var user: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    var authService: AuthenticationService
    
    init(authService: AuthenticationService) {
        self.authService = authService
        
        // Subscribe to authentication changes
        authService.$currentUser
            .sink { [weak self] user in
                self?.user = user
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Profile Management
    
    func updateProfile(name: String, phone: String, location: String) {
        guard let currentUser = user else { return }
        
        isLoading = true
        errorMessage = nil
        
        // Create updated user
        let updatedUser = User(
            id: currentUser.id,
            name: name,
            email: currentUser.email,
            phoneNumber: phone,
            userType: currentUser.userType,
            location: location,
            profileImageURL: currentUser.profileImageURL,
            authProvider: currentUser.authProvider,
            oauthUserId: currentUser.oauthUserId,
            childInfo: currentUser.childInfo
        )
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            // Update the user
            self.user = updatedUser
            self.authService.setCurrentUser(updatedUser)
            
            self.isLoading = false
        }
    }
    
    func updateParentProfile(childName: String, childAge: Int, childDiagnosis: String) {
        guard let currentUser = user, currentUser.userType == .parent else { return }
        
        isLoading = true
        errorMessage = nil
        
        // Create updated user with parent-specific properties
        let childInfo = ChildInfo(
            name: childName,
            age: childAge,
            diagnosis: childDiagnosis
        )
        
        let updatedUser = User(
            id: currentUser.id,
            name: currentUser.name,
            email: currentUser.email,
            phoneNumber: currentUser.phoneNumber,
            userType: currentUser.userType,
            location: currentUser.location,
            profileImageURL: currentUser.profileImageURL,
            authProvider: currentUser.authProvider,
            oauthUserId: currentUser.oauthUserId,
            childInfo: childInfo
        )
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            // Update the user
            self.user = updatedUser
            self.authService.setCurrentUser(updatedUser)
            
            self.isLoading = false
        }
    }
    
    func updateProfileImage(_ image: UIImage) {
        guard let currentUser = user else { return }
        
        isLoading = true
        errorMessage = nil
        
        // In a real app, we would upload the image to a server
        // and get back a URL. For now, we'll just simulate this.
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self = self else { return }
            
            // Create updated user with new image URL
            let updatedUser = User(
                id: currentUser.id,
                name: currentUser.name,
                email: currentUser.email,
                phoneNumber: currentUser.phoneNumber,
                userType: currentUser.userType,
                location: currentUser.location,
                profileImageURL: "https://example.com/profile/\(currentUser.id).jpg",
                authProvider: currentUser.authProvider,
                oauthUserId: currentUser.oauthUserId,
                childInfo: currentUser.childInfo
            )
            
            // Update the user
            self.user = updatedUser
            self.authService.setCurrentUser(updatedUser)
            
            self.isLoading = false
        }
    }
    
    // MARK: - Authentication Actions
    
    func signOut() {
        authService.logout()
    }
}