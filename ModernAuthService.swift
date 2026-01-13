import Foundation

/// Modern authentication service implementation using async/await
final class ModernAuthService: AuthProviding {
    // MARK: - Properties
    
    private let apiClient = APIClient.shared
    private let keychainService = KeychainService.shared
    
    // Base URL - should match NetworkService configuration
    private var baseURL: String {
        NetworkService.shared.currentBaseURL
    }
    
    // MARK: - AuthProviding Implementation
    
    func login(with request: LoginRequest) async throws -> LoginResponse {
        guard let url = URL(string: "\(baseURL)/auth/login") else {
            throw APIError.validationError("Invalid URL")
        }
        
        let urlRequest = try apiClient.buildRequest(
            url: url,
            method: "POST",
            body: request
        )
        
        let response: LoginResponse = try await apiClient.send(urlRequest)
        
        // Store tokens
        storeTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
        
        return response
    }
    
    func register(_ request: RegisterRequest) async throws -> LoginResponse {
        guard let url = URL(string: "\(baseURL)/auth/register") else {
            throw APIError.validationError("Invalid URL")
        }
        
        let urlRequest = try apiClient.buildRequest(
            url: url,
            method: "POST",
            body: request
        )
        
        let response: LoginResponse = try await apiClient.send(urlRequest)
        
        // Store tokens
        storeTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
        
        return response
    }
    
    func registerWithOTP(_ request: RegisterWithOTPRequest) async throws -> LoginResponse {
        guard let url = URL(string: "\(baseURL)/auth/register-with-otp") else {
            throw APIError.validationError("Invalid URL")
        }
        
        let urlRequest = try apiClient.buildRequest(
            url: url,
            method: "POST",
            body: request
        )
        
        let response: LoginResponse = try await apiClient.send(urlRequest)
        
        // Store tokens
        storeTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
        
        return response
    }
    
    func sendOTP(_ request: SendOTPRequest) async throws -> SendOTPResponse {
        guard let url = URL(string: "\(baseURL)/auth/send-otp") else {
            throw APIError.validationError("Invalid URL")
        }
        
        let urlRequest = try apiClient.buildRequest(
            url: url,
            method: "POST",
            body: request
        )
        
        return try await apiClient.send(urlRequest)
    }
    
    func verifyOTP(_ request: VerifyOTPRequest) async throws -> VerifyOTPResponse {
        guard let url = URL(string: "\(baseURL)/auth/verify-otp") else {
            throw APIError.validationError("Invalid URL")
        }
        
        let urlRequest = try apiClient.buildRequest(
            url: url,
            method: "POST",
            body: request
        )
        
        let response: VerifyOTPResponse = try await apiClient.send(urlRequest)
        
        // If login-style OTP verification, store tokens
        if let accessToken = response.accessToken, let refreshToken = response.refreshToken {
            storeTokens(accessToken: accessToken, refreshToken: refreshToken)
        }
        
        return response
    }
    
    func signInWithApple(identityToken: String, userIdentifier: String) async throws -> LoginResponse {
        guard let url = URL(string: "\(baseURL)/auth/apple-signin") else {
            throw APIError.validationError("Invalid URL")
        }
        
        struct AppleSignInRequest: Codable {
            let identityToken: String
            let userIdentifier: String
            
            enum CodingKeys: String, CodingKey {
                case identityToken = "identity_token"
                case userIdentifier = "user_identifier"
            }
        }
        
        let request = AppleSignInRequest(identityToken: identityToken, userIdentifier: userIdentifier)
        
        let urlRequest = try apiClient.buildRequest(
            url: url,
            method: "POST",
            body: request
        )
        
        let response: LoginResponse = try await apiClient.send(urlRequest)
        
        // Store tokens
        storeTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
        
        return response
    }
    
    func signInWithGoogle(idToken: String) async throws -> LoginResponse {
        guard let url = URL(string: "\(baseURL)/auth/google-signin") else {
            throw APIError.validationError("Invalid URL")
        }
        
        struct GoogleSignInRequest: Codable {
            let idToken: String
            
            enum CodingKeys: String, CodingKey {
                case idToken = "id_token"
            }
        }
        
        let request = GoogleSignInRequest(idToken: idToken)
        
        let urlRequest = try apiClient.buildRequest(
            url: url,
            method: "POST",
            body: request
        )
        
        let response: LoginResponse = try await apiClient.send(urlRequest)
        
        // Store tokens
        storeTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
        
        return response
    }
    
    func validateToken() async throws -> UserResponse {
        guard let url = URL(string: "\(baseURL)/auth/me") else {
            throw APIError.validationError("Invalid URL")
        }
        
        guard let token = getAccessToken() else {
            throw APIError.invalidCredentials
        }
        
        let urlRequest = try apiClient.buildAuthenticatedRequest(
            url: url,
            method: "GET",
            token: token
        )
        
        return try await apiClient.send(urlRequest)
    }
    
    func refreshToken() async throws -> LoginResponse {
        guard let url = URL(string: "\(baseURL)/auth/refresh") else {
            throw APIError.validationError("Invalid URL")
        }
        
        guard let refreshToken = keychainService.retrieve(key: "refresh_token") else {
            throw APIError.invalidCredentials
        }
        
        struct RefreshRequest: Codable {
            let refreshToken: String
            
            enum CodingKeys: String, CodingKey {
                case refreshToken = "refresh_token"
            }
        }
        
        let request = RefreshRequest(refreshToken: refreshToken)
        
        let urlRequest = try apiClient.buildRequest(
            url: url,
            method: "POST",
            body: request
        )
        
        let response: LoginResponse = try await apiClient.send(urlRequest)
        
        // Store new tokens
        storeTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
        
        return response
    }
    
    // MARK: - Token Management
    
    private func storeTokens(accessToken: String, refreshToken: String) {
        keychainService.store(key: "access_token", value: accessToken)
        keychainService.store(key: "refresh_token", value: refreshToken)
    }
    
    func getAccessToken() -> String? {
        return keychainService.retrieve(key: "access_token")
    }
    
    func clearTokens() {
        keychainService.delete(key: "access_token")
        keychainService.delete(key: "refresh_token")
    }
}
