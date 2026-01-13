import Foundation

/// Protocol defining authentication service interface
protocol AuthProviding {
    // MARK: - Login & Registration
    
    /// Login with email and password
    /// - Parameter request: Login credentials
    /// - Returns: Login response with user data and tokens
    func login(with request: LoginRequest) async throws -> LoginResponse
    
    /// Register a new user
    /// - Parameter request: Registration data
    /// - Returns: Login response with user data and tokens
    func register(_ request: RegisterRequest) async throws -> LoginResponse
    
    /// Register with OTP verification
    /// - Parameter request: Registration data with OTP
    /// - Returns: Login response with user data and tokens
    func registerWithOTP(_ request: RegisterWithOTPRequest) async throws -> LoginResponse
    
    // MARK: - OTP Authentication
    
    /// Send OTP to email
    /// - Parameter request: Email and purpose
    /// - Returns: Response confirming OTP sent
    func sendOTP(_ request: SendOTPRequest) async throws -> SendOTPResponse
    
    /// Verify OTP code
    /// - Parameter request: Email and OTP code
    /// - Returns: Verification response with optional user data
    func verifyOTP(_ request: VerifyOTPRequest) async throws -> VerifyOTPResponse
    
    // MARK: - OAuth
    
    /// Sign in with Apple
    /// - Parameters:
    ///   - identityToken: Apple identity token
    ///   - userIdentifier: Apple user identifier
    /// - Returns: Login response with user data and tokens
    func signInWithApple(identityToken: String, userIdentifier: String) async throws -> LoginResponse
    
    /// Sign in with Google
    /// - Parameter idToken: Google ID token
    /// - Returns: Login response with user data and tokens
    func signInWithGoogle(idToken: String) async throws -> LoginResponse
    
    // MARK: - Token Management
    
    /// Validate current access token
    /// - Returns: User data if token is valid
    func validateToken() async throws -> UserResponse
    
    /// Refresh access token
    /// - Returns: New tokens
    func refreshToken() async throws -> LoginResponse
}
