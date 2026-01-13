import Foundation
import Combine
import os.log

enum AuthError: Error, LocalizedError {
    case noCurrentUser
    case saveFailed(Error)
    case loadFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .noCurrentUser:
            return "No user is currently logged in"
        case .saveFailed(let error):
            return "Failed to save user data: \(error.localizedDescription)"
        case .loadFailed(let error):
            return "Failed to load user data: \(error.localizedDescription)"
        }
    }
}

/// A service to manage user authentication state and persistence
@MainActor
final class AuthService: ObservableObject {
    // MARK: - Shared Instance
    static let shared = AuthService()
    
    // MARK: - Published Properties
    @Published private(set) var currentUser: User?
    @Published var isLoggedIn: Bool = false
    
    // MARK: - Private Properties
    private let userDefaults = UserDefaults.standard
    private let userKey = "currentUser"
    private let jsonEncoder = JSONEncoder()
    private let jsonDecoder = JSONDecoder()
    private var cancellables = Set<AnyCancellable>()
    
    // Private initializer to enforce singleton
    private init() {
        loadUser()
        print("🔑 AuthService initialized")
    }
    
    // MARK: - Public Methods
    
    /// Sets the current user and saves it to UserDefaults
    /// - Parameter user: The user to set as current
    func setCurrentUser(_ user: User) {
        do {
            let data = try jsonEncoder.encode(user)
            userDefaults.set(data, forKey: userKey)
            currentUser = user
            isLoggedIn = true
            print("✅ User logged in: \(user.name)")
        } catch {
            print("❌ Failed to save user: \(error.localizedDescription)")
        }
    }
    
    /// Updates the current user's information
    /// - Parameter update: A closure that receives the current user for modification
    func updateCurrentUser(_ update: (inout User) -> Void) {
        guard var user = currentUser else { return }
        update(&user)
        setCurrentUser(user)
    }
    
    /// Signs out the current user. Throws if underlying API fails.
    func signOut() throws {
        // Clear user data from UserDefaults
        userDefaults.removeObject(forKey: userKey)
        currentUser = nil
        isLoggedIn = false
        print("✅ User signed out")
    }
    
    /// Logs out the current user (legacy method)
    func logout() {
        do {
            try signOut()
        } catch {
            print("❌ Failed to sign out: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Private Methods
    
    private func loadUser() {
        guard let data = userDefaults.data(forKey: userKey) else {
            print("ℹ️ No saved user found")
            return
        }
        
        do {
            let user = try jsonDecoder.decode(User.self, from: data)
            currentUser = user
            isLoggedIn = true
            print("✅ Loaded user: \(user.name)")
        } catch {
            print("❌ Failed to load user: \(error.localizedDescription)")
            // If we can't decode the user, remove the corrupted data
            userDefaults.removeObject(forKey: userKey)
        }
    }
}