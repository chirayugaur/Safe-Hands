import Foundation
import SwiftUI
import Combine
import os.log

/// Represents authentication-related errors
enum AuthenticationError: Error, LocalizedError, Equatable, Identifiable {
    case invalidCredentials
    case userAlreadyExists
    case networkError                   // <- changed: removed associated Error payload for compatibility
    case weakPassword
    case invalidOTP
    case otpExpired
    case emailNotFound
    case rateLimited(seconds: Int)
    case serverError(String)
    case validationError(String)
    case unknown(String)
    
    // Simple message accessor
    var message: String {
        errorDescription ?? "An unknown error occurred"
    }
    
    // Identifiable conformance — use the localized message as stable id
    var id: String { errorDescription ?? UUID().uuidString }
    
    // MARK: - LocalizedError Conformance
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid email or password"
        case .networkError:
            return "Network connection issue. Please check your internet connection"
        case .userAlreadyExists:
            return "An account already exists with this email"
        case .weakPassword:
            return "Password must be at least 8 characters with numbers and special characters"
        case .invalidOTP:
            return "Invalid verification code"
        case .otpExpired:
            return "Verification code has expired"
        case .emailNotFound:
            return "No account found with this email"
        case .rateLimited(let seconds):
            return "Too many attempts. Please wait \(seconds) seconds before trying again"
        case .serverError(let message):
            return "Server error: \(message)"
        case .validationError(let message):
            return "Validation error: \(message)"
        case .unknown(let message):
            return message.isEmpty ? "An unknown error occurred" : message
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .invalidCredentials, .invalidOTP:
            return "Please check your credentials and try again."
        case .userAlreadyExists:
            return "Try signing in instead or use a different email address."
        case .otpExpired:
            return "Request a new verification code."
        case .rateLimited(let seconds):
            return "Please wait \(seconds) seconds before trying again."
        case .networkError:
            return "Please check your internet connection and try again."
        default:
            return "Please try again later."
        }
    }
    
    // MARK: - Equatable Conformance
    
    static func == (lhs: AuthenticationError, rhs: AuthenticationError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidCredentials, .invalidCredentials):
            return true
        case (.networkError, .networkError):
            return true
        case (.userAlreadyExists, .userAlreadyExists):
            return true
        case (.weakPassword, .weakPassword):
            return true
        case (.invalidOTP, .invalidOTP):
            return true
        case (.otpExpired, .otpExpired):
            return true
        case (.emailNotFound, .emailNotFound):
            return true
        case (.rateLimited(let lhsSeconds), .rateLimited(let rhsSeconds)):
            return lhsSeconds == rhsSeconds
        case (.serverError(let lhsMessage), .serverError(let rhsMessage)):
            return lhsMessage == rhsMessage
        case (.validationError(let lhsMessage), .validationError(let rhsMessage)):
            return lhsMessage == rhsMessage
        case (.unknown(let lhsMessage), .unknown(let rhsMessage)):
            return lhsMessage == rhsMessage
        default:
            return false
        }
    }
    
    /// Suggested action for the user
    var suggestedAction: String? {
        switch self {
        case .invalidCredentials:
            return "Check your email and password"
        case .networkError:
            return "Check your internet connection and try again"
        case .userAlreadyExists:
            return "Try logging in instead"
        case .weakPassword:
            return "Use a stronger password"
        case .invalidOTP:
            return "Please check the code and try again"
        case .otpExpired:
            return "Request a new verification code"
        case .emailNotFound:
            return "Would you like to create an account?"
        case .rateLimited:
            return "Wait before trying again"
        case .serverError:
            return "Our team has been notified. Please try again later"
        case .validationError:
            return "Please correct the highlighted fields"
        case .unknown:
            return "Please try again"
        }
    }
    
    /// Whether this error should show a "Try Again" button
    var showRetryButton: Bool {
        switch self {
        case .networkError, .serverError, .unknown:
            return true
        case .invalidCredentials, .userAlreadyExists, .weakPassword, .invalidOTP, .otpExpired, .emailNotFound, .rateLimited, .validationError:
            return false
        }
    }
    
    /// Convert from APIError
    static func from(_ apiError: APIError) -> AuthenticationError {
        switch apiError {
        case .emailNotFound:
            return .emailNotFound
        case .emailAlreadyExists:
            return .userAlreadyExists
        case .invalidOTP:
            return .invalidOTP
        case .otpExpired:
            return .otpExpired
        case .rateLimited(let seconds):
            return .rateLimited(seconds: seconds)
        case .serverError(let message):
            return .serverError(message)
        case .networkError:
            return .networkError
        case .invalidCredentials:
            return .invalidCredentials
        case .weakPassword:
            return .weakPassword
        case .validationError(let message):
            return .validationError(message)
        case .unknown(let message):
            return .unknown(message)
        }
    }
}

enum AuthenticationState: Equatable {
    case initial
    case emailEntered(String)
    case otpSent(String)
    case otpVerified(String)
    case registrationComplete
    case authenticated
}

/// Manages user authentication state and operations
@MainActor
final class AuthenticationService: ObservableObject {
    // MARK: - Shared Instance
    
    static let shared = AuthenticationService()
    
    // MARK: - Private Properties
    
    private let authService: AuthService
    private let networkService = NetworkService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Published Properties
    
    @Published var currentUser: User?                  // opened setter for immediate unblock (TODO: revert to private(set) and use setCurrentUser)
    @Published private(set) var isAuthenticated = false
    @Published private(set) var authState: AuthenticationState = .initial
    @Published private(set) var isLoading = false
    @Published var authError: AuthenticationError?     // opened setter for immediate unblock (TODO: revert to private(set) and use setAuthError)
    
    // OTP-related state
    @Published var pendingEmail: String = ""
    @Published var pendingUserData: (name: String, userType: UserType, childName: String?, childAge: Int?, childDiagnosis: String?)?
    
    // MARK: - Initialization
    
    private init(authService: AuthService = .shared) {
        self.authService = authService
        
        // Load initial user state
        if let user = authService.currentUser {
            currentUser = user
            isAuthenticated = true
            authState = .authenticated
        }
        
        AppLogger.auth.info("AuthenticationService initialized")
    }
    
    // MARK: - Public Setters
    
    /// Sets the authentication error safely on the main queue
    /// - Parameter error: The error to set, or nil to clear
    func setAuthError(_ error: AuthenticationError?) {
        DispatchQueue.main.async { [weak self] in
            self?.authError = error
        }
    }
    
    /// Sets the current user safely on the main queue
    /// - Parameter user: The user to set, or nil to clear
    func setCurrentUser(_ user: User?) {
        DispatchQueue.main.async { [weak self] in
            self?.currentUser = user
        }
    }

    // MARK: - Error Handling
    
    private func handleError(_ error: Error) {
        isLoading = false
        
        if let authError = error as? AuthenticationError {
            self.authError = authError
            AppLogger.auth.error("Authentication error: \(authError.localizedDescription)")
        } else if let appError = error as? AppError {
            self.authError = .unknown(appError.localizedDescription)
            AppLogger.auth.error("App error: \(appError.localizedDescription)")
        } else {
            let nsError = error as NSError
            self.authError = .unknown(nsError.localizedDescription)
            AppLogger.auth.error("Unknown error: \(nsError), \(nsError.userInfo)")
        }
    }
    
    // MARK: - Authentication Methods
    
    /// Performs a quick demo login without requiring backend authentication
    /// - Parameter completion: Optional completion handler called when login completes
    func quickDemoLogin(completion: ((Result<User, Error>) -> Void)? = nil) {
        isLoading = true
        authError = nil
        
        // Create a demo user
        let demoUser = User(
            id: "demo_user_\(UUID().uuidString.prefix(8))",
            name: "Demo Parent",
            email: "demo@kindred.com",
            phoneNumber: "+1234567890",
            userType: .parent,
            location: "New York, NY",
            childInfo: ChildInfo(
                name: "Alex",
                age: 8,
                diagnosis: "Autism Spectrum",
                additionalNotes: "Loves music and sensory toys"
            )
        )
        
        // Update state on main thread after a small delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            do {
                self.authService.setCurrentUser(demoUser)
                self.currentUser = demoUser
                self.isAuthenticated = true
                self.isLoading = false
                completion?(.success(demoUser))
            } catch {
                self.isLoading = false
                self.authError = .unknown(error.localizedDescription)
                completion?(.failure(error))
            }
        }
    }
    
    /// Signs out the current user
    func signOut() {
        do {
            try authService.signOut()
            currentUser = nil
            isAuthenticated = false
            authError = nil
        } catch {
            // If your project has `networkError(_:)` that requires an Error, pass `error` directly.
            // If networkError expects a String, wrap it in SimpleError (see below).
            #if canImport(Kindred.Utils.ErrorHandler)
            ErrorHandler.shared.networkError(error) // <-- implement or adapt as needed
            #else
            print("Sign out error: \(error.localizedDescription)")
            #endif
        }
    }
    
    // MARK: - Authentication
    
    private func checkAuthenticationStatus() {
        if let accessToken = networkService.getAccessToken() {
            // Validate token with backend to ensure it's still valid
            validateTokenWithBackend(accessToken: accessToken)
        }
    }
    
    private func validateTokenWithBackend(accessToken: String) {
        networkService.validateAccessToken()
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure = completion {
                        // Token is invalid or expired, try to refresh
                        self?.attemptTokenRefresh()
                    }
                },
                receiveValue: { [weak self] userResponse in
                    // Token is valid, create user object and authenticate
                    self?.currentUser = User(from: userResponse)
                    self?.isAuthenticated = true
                }
            )
            .store(in: &cancellables)
    }
    
    private func attemptTokenRefresh() {
        networkService.refreshAccessToken()
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure = completion {
                        // Refresh failed, user needs to login again
                        self?.isAuthenticated = false
                        self?.currentUser = nil
                    }
                },
                receiveValue: { [weak self] in
                    // Refresh successful, now validate the new token
                    if let newAccessToken = self?.networkService.getAccessToken() {
                        self?.validateTokenWithBackend(accessToken: newAccessToken)
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func login(email: String, password: String) {
        isLoading = true
        authError = nil
        
        // Basic validation
        if email.isEmpty || password.isEmpty {
            authError = .invalidCredentials
            isLoading = false
            return
        }
        
        networkService.login(email: email, password: password)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        // Handle different error types
                        if let networkError = error as? NetworkError {
                            switch networkError {
                            case .serverError(let message):
                                self?.authError = message.contains("Invalid credentials") ? .invalidCredentials : .networkError
                            default:
                                self?.authError = .networkError
                            }
                        } else {
                            // Handle URLSession errors
                            self?.authError = .networkError
                        }
                    }
                },
                receiveValue: { [weak self] loginResponse in
                    // Store tokens securely
                    self?.networkService.storeTokens(
                        accessToken: loginResponse.accessToken,
                        refreshToken: loginResponse.refreshToken
                    )
                    
                    // Create User object from API response
                    self?.currentUser = User(from: loginResponse.user)
                    self?.isAuthenticated = true
                }
            )
            .store(in: &cancellables)
    }
    
    func register(name: String, email: String, password: String, confirmPassword: String, userType: UserType, childName: String? = nil, childAge: Int? = nil, childDiagnosis: String? = nil) {
        isLoading = true
        authError = nil
        
        // Validation
        if name.isEmpty || email.isEmpty || password.isEmpty {
            authError = .invalidCredentials
            isLoading = false
            return
        }
        
        if password != confirmPassword {
            authError = .invalidCredentials
            isLoading = false
            return
        }
        
        if password.count < 8 {
            authError = .weakPassword
            isLoading = false
            return
        }
        
        networkService.register(
            name: name,
            email: email,
            password: password,
            userType: userType,
            childName: childName,
            childAge: childAge,
            childDiagnosis: childDiagnosis
        )
        .sink(
            receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                
                if case .failure(let error) = completion {
                    // Handle different error types
                    if let networkError = error as? NetworkError {
                        switch networkError {
                        case .serverError(let message):
                            if message.contains("already registered") {
                                self?.authError = .userAlreadyExists
                            } else if message.contains("Password must be") {
                                self?.authError = .weakPassword
                            } else {
                                self?.authError = .networkError
                            }
                        default:
                            self?.authError = .networkError
                        }
                    } else {
                        self?.authError = .networkError
                    }
                }
            },
            receiveValue: { [weak self] loginResponse in
                // Store tokens securely
                self?.networkService.storeTokens(
                    accessToken: loginResponse.accessToken,
                    refreshToken: loginResponse.refreshToken
                )
                
                // Create User object from API response
                self?.currentUser = User(from: loginResponse.user)
                self?.isAuthenticated = true
            }
        )
        .store(in: &cancellables)
    }
    
    func logout() {
        // Clear stored tokens
        networkService.clearTokens()
        
        // Sign out from auth service
        signOut()
    }
    
    // MARK: - OTP Authentication Flow
    
    func startLoginWithOTP(email: String) {
        guard !email.isEmpty else {
            authError = .invalidCredentials
            return
        }
        
        isLoading = true
        authError = nil
        pendingEmail = email
        
        Task {
            do {
                let _ = try await networkService.sendOTPAsync(email: email, purpose: "login")
                await MainActor.run {
                    self.isLoading = false
                    self.authState = .otpSent(email)
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    // Convert APIError to AuthenticationError
                    if let apiError = error as? APIError {
                        self.authError = AuthenticationError.from(apiError)
                    } else {
                        self.authError = .networkError
                    }
                }
            }
        }
    }
    
    func startRegistrationWithOTP(email: String, name: String, userType: UserType, childName: String? = nil, childAge: Int? = nil, childDiagnosis: String? = nil) {
        guard !email.isEmpty, !name.isEmpty else {
            authError = .invalidCredentials
            return
        }
        
        isLoading = true
        authError = nil
        pendingEmail = email
        pendingUserData = (name: name, userType: userType, childName: childName, childAge: childAge, childDiagnosis: childDiagnosis)
        
        Task {
            do {
                let _ = try await networkService.sendOTPAsync(email: email, purpose: "verification")
                await MainActor.run {
                    self.isLoading = false
                    self.authState = .otpSent(email)
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    // Convert APIError to AuthenticationError
                    if let apiError = error as? APIError {
                        self.authError = AuthenticationError.from(apiError)
                    } else {
                        self.authError = .networkError
                    }
                }
            }
        }
    }
    
    func verifyOTPAndCompleteAuth(otp: String, password: String? = nil) {
        guard !otp.isEmpty else {
            authError = .invalidOTP
            return
        }
        
        isLoading = true
        authError = nil
        
        Task {
            do {
                // First verify the OTP
                let otpResponse = try await networkService.verifyOTPAsync(email: pendingEmail, otp: otp)
                
                if otpResponse.verified {
                    // Check if this is a login flow and we got user data back
                    if let user = otpResponse.user, let accessToken = otpResponse.accessToken, let refreshToken = otpResponse.refreshToken {
                        // ATOMIC STATE TRANSITION - All state changes happen together
                        await MainActor.run {
                            print("✅ Login successful - Transitioning to authenticated state")
                            
                            // Step 1: Store tokens FIRST (critical for authenticated requests)
                            self.networkService.storeTokens(accessToken: accessToken, refreshToken: refreshToken)
                            
                            // Step 2: Create user object
                            self.currentUser = User(from: user)
                            
                            // Step 3: Set authentication state IMMEDIATELY (no delays)
                            self.isAuthenticated = true
                            self.authState = .authenticated
                            
                            // Step 4: Clear loading and pending data
                            self.isLoading = false
                            self.clearPendingData()
                            
                            // Step 5: Clear any verification token to prevent re-use
                            self.networkService.currentVerificationToken = nil
                            
                            print("✅ Authentication state transition complete")
                        }
                    } else {
                        // Standard registration flow
                        await handleOTPVerification(password: password)
                    }
                } else {
                    await MainActor.run {
                        self.isLoading = false
                        self.authError = .invalidOTP
                        // Clear verification token on failure
                        self.networkService.currentVerificationToken = nil
                    }
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    
                    // Clear verification token on any error
                    self.networkService.currentVerificationToken = nil
                    
                    // Enhanced error handling
                    let errorMessage = error.localizedDescription.lowercased()
                    if errorMessage.contains("expired") {
                        self.authError = .otpExpired
                    } else if errorMessage.contains("invalid") || errorMessage.contains("wrong") {
                        self.authError = .invalidOTP
                    } else if errorMessage.contains("network") || errorMessage.contains("connection") {
                        self.authError = .networkError
                    } else if errorMessage.contains("replay") {
                        self.authError = .invalidOTP // Token replay detected
                        print("⚠️ Token replay detected - clearing verification state")
                    } else {
                        self.authError = .invalidOTP // Default to invalid OTP for verification errors
                    }
                }
            }
        }
    }
    
    private func handleOTPVerification(password: String? = nil) async {
        // If we have pending registration data, complete registration
        if let userData = pendingUserData, let password = password {
            do {
                let loginResponse = try await networkService.registerWithOTPAsync(
                    name: userData.name,
                    email: pendingEmail,
                    password: password,
                    userType: userData.userType,
                    childName: userData.childName,
                    childAge: userData.childAge,
                    childDiagnosis: userData.childDiagnosis
                )
                
                await MainActor.run {
                    // Store tokens
                    self.networkService.storeTokens(
                        accessToken: loginResponse.accessToken,
                        refreshToken: loginResponse.refreshToken
                    )
                    
                    // Create user object
                    self.currentUser = User(from: loginResponse.user)
                    self.isAuthenticated = true
                    self.authState = .authenticated
                    self.isLoading = false
                    
                    // Clear pending data
                    self.clearPendingData()
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    if error.localizedDescription.contains("already exists") {
                        self.authError = .userAlreadyExists
                    } else {
                        self.authError = .networkError
                    }
                }
            }
        } else {
            // This is a login flow - OTP verification completes authentication
            await MainActor.run {
                self.authState = .otpVerified(self.pendingEmail)
                
                // Create a basic user object for OTP-only login
                // In a production app, you'd fetch full user data from an endpoint
                self.currentUser = User(
                    name: "User", // Default name - would be fetched from API
                    email: self.pendingEmail,
                    phoneNumber: "",
                    userType: .parent, // Default - would be fetched from API
                    location: ""
                )
                
                self.isAuthenticated = true
                self.authState = .authenticated
                self.isLoading = false
                self.clearPendingData()
            }
        }
    }
    
    func resendOTP() {
        guard !pendingEmail.isEmpty else { return }
        
        let purpose = pendingUserData != nil ? "verification" : "login"
        
        Task {
            do {
                let _ = try await networkService.sendOTPAsync(email: pendingEmail, purpose: purpose)
                // Success is handled by the OTP view
            } catch {
                await MainActor.run {
                    self.authError = .networkError
                }
            }
        }
    }
    
    private func clearPendingData() {
        pendingEmail = ""
        pendingUserData = nil
    }
    
    // KEEP A SINGLE resetAuthState (consolidated) — removed the earlier duplicate
    func resetAuthState() {
        currentUser = nil
        isAuthenticated = false
        authState = .initial
        authError = nil
        pendingEmail = ""
        pendingUserData = nil
    }
    
    // MARK: - Password Reset
    
    func resetPassword(email: String) {
        isLoading = true
        authError = nil
        
        // For now, just simulate success
        // You can implement actual password reset API call later
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.isLoading = false
        }
    }
    
    // MARK: - Social Login
    
    func loginWithApple(identityToken: String, userIdentifier: String, name: String?) {
        isLoading = true
        authError = nil
        
        networkService.signInWithApple(identityToken: identityToken, userIdentifier: userIdentifier)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        if let networkError = error as? NetworkError {
                            switch networkError {
                            case .serverError:
                                self?.authError = .networkError
                            default:
                                self?.authError = .networkError
                            }
                        } else {
                            self?.authError = .networkError
                        }
                    }
                },
                receiveValue: { [weak self] loginResponse in
                    // Store tokens securely
                    self?.networkService.storeTokens(
                        accessToken: loginResponse.accessToken,
                        refreshToken: loginResponse.refreshToken
                    )
                    
                    // Create User object from API response
                    self?.currentUser = User(from: loginResponse.user)
                    self?.isAuthenticated = true
                }
            )
            .store(in: &cancellables)
    }
    
    func loginWithGoogle(idToken: String, name: String, email: String) {
        isLoading = true
        authError = nil
        
        networkService.signInWithGoogle(idToken: idToken)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        if let networkError = error as? NetworkError {
                            switch networkError {
                            case .serverError:
                                self?.authError = .networkError
                            default:
                                self?.authError = .networkError
                            }
                        } else {
                            self?.authError = .networkError
                        }
                    }
                },
                receiveValue: { [weak self] loginResponse in
                    // Store tokens securely
                    self?.networkService.storeTokens(
                        accessToken: loginResponse.accessToken,
                        refreshToken: loginResponse.refreshToken
                    )
                    
                    // Create User object from API response
                    self?.currentUser = User(from: loginResponse.user)
                    self?.isAuthenticated = true
                }
            )
            .store(in: &cancellables)
    }
}
