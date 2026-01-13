import SwiftUI
import AuthenticationServices

struct LoginWithOTPView: View {
    @EnvironmentObject var authService: AuthenticationService
    private let networkService = NetworkService.shared     // use shared singleton directly
    @State private var email = ""
    @State private var showRegister = false
    @State private var navigateToOTP = false
    @State private var showEmailLogin = false
    @StateObject private var googleSignInService = GoogleSignInService()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                // Logo and welcome text
                VStack(spacing: 15) {
                    Image(systemName: "heart.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(Color.accentColor)
                    
                    Text("Welcome to Kindred")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Supporting families together")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.top, 50)
                
                if showEmailLogin {
                    // Email login form
                    VStack(spacing: 20) {
                        // Email field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email Address")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            TextField("Enter your email", text: $email)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .textContentType(.emailAddress)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                        }
                        .padding(.horizontal, 25)
                        
                        // Send Code button
                        Button(action: sendOTP) {
                            HStack {
                                if authService.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Text("Send Verification Code")
                                        .fontWeight(.semibold)
                                        .font(.body)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                        }
                        .background(email.isValidEmail && !authService.isLoading ? Color.accentColor : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.horizontal, 25)
                        .disabled(!email.isValidEmail || authService.isLoading)
                        
                        // Back to social login
                        Button(action: {
                            showEmailLogin = false
                        }) {
                            Text("← Back to other options")
                                .font(.subheadline)
                                .foregroundColor(.accentColor)
                        }
                    }
                } else {
                    // Social login options
                    VStack(spacing: 16) {
                        // Apple Sign In
                        SocialAuthButton(provider: .apple, isLoading: authService.isLoading, appleAction: { credential in
                            handleAppleSignIn(credential)
                        })
                        
                        // Google Sign In
                        SocialAuthButton(provider: .google, isLoading: authService.isLoading) {
                            signInWithGoogle()
                        }
                        
                        // Divider
                        HStack {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.gray.opacity(0.3))
                            
                            Text("or")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 16)
                            
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.gray.opacity(0.3))
                        }
                        .padding(.horizontal, 25)
                        
                        // Email Sign In
                        SocialAuthButton(provider: .email, isLoading: authService.isLoading) {
                            showEmailLogin = true
                        }
                    }
                    .padding(.horizontal, 25)
                }
                
                // Connection status indicator
                if networkService.connectionStatus == .disconnected {
                    HStack {
                        Image(systemName: "wifi.slash")
                            .foregroundColor(.red)
                        Text("Connection issue. Please check your network.")
                            .font(.caption)
                            .foregroundColor(.red)
                        
                        // Retry button currently no-op to avoid calling a non-existent API.
                        // TODO: If your NetworkService defines `retryConnection()` (async), replace the action below with:
                        // Task { await networkService.retryConnection() }
                        Button("Retry") {
                            // No-op fallback — avoids build error if NetworkService doesn't implement retryConnection().
                            // If you add `retryConnection()` to NetworkService, call it here.
                        }
                        .font(.caption)
                        .foregroundColor(.blue)
                    }
                    .padding(.horizontal, 25)
                } else if networkService.connectionStatus == .testing {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Testing connection...")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 25)
                }
                
                // Debug status chip (visible in all states)
                HStack(spacing: 8) {
                    Circle()
                        .fill(networkService.connectionStatus == .connected ? Color.green : (networkService.connectionStatus == .testing ? Color.orange : Color.red))
                        .frame(width: 8, height: 8)
                    Text("Backend: \(networkService.currentBaseURL)")
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text("·")
                    Text(statusText(for: networkService.connectionStatus))
                }
                .font(.caption2)
                .foregroundColor(.secondary)
                .padding(8)
                .background(
                    Capsule().fill(Color(.systemGray6))
                )
                .overlay(
                    Capsule().stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, 25)
                
                // Enhanced error display
                if let error = authService.authError {
                    ErrorDisplayView(
                        error: error,
                        onRetry: {
                            authService.resetAuthState()
                        },
                        onAction: {
                            switch error {
                            case .emailNotFound:
                                showRegister = true
                            case .userAlreadyExists:
                                // Already on login screen, just clear error
                                authService.resetAuthState()
                            default:
                                break
                            }
                        }
                    )
                    .padding(.horizontal, 25)
                }
                
                Spacer()
                
                // Register option
                VStack(spacing: 20) {
                    HStack {
                        Text("New to Kindred?")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Button(action: {
                            showRegister = true
                        }) {
                            Text("Create Account")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.accentColor)
                        }
                    }
                }
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToOTP) {
                OTPVerificationView(
                    email: email,
                    purpose: "login",
                    onOTPVerified: {
                        // AuthenticationService state will handle navigation
                    },
                    onBackPressed: {
                        navigateToOTP = false
                        authService.resetAuthState()
                    }
                )
                .environmentObject(authService)
            }
            .sheet(isPresented: $showRegister) {
                RegisterWithOTPView()
                    .environmentObject(authService)
            }
            .onChange(of: authService.authState) { _, state in
                switch state {
                case .otpSent(_):
                    navigateToOTP = true
                default:
                    break
                }
            }
        }
    }
    
    private func sendOTP() {
        authService.startLoginWithOTP(email: email.lowercased().trimmingCharacters(in: .whitespaces))
    }
    
    private func handleAppleSignIn(_ credential: ASAuthorizationAppleIDCredential) {
        guard let identityTokenData = credential.identityToken,
              let identityToken = String(data: identityTokenData, encoding: .utf8) else {
            authService.setAuthError(.networkError)
            return
        }
        
        let userIdentifier = credential.user
        
        // Extract name from credential
        var fullName: String?
        if let givenName = credential.fullName?.givenName,
           let familyName = credential.fullName?.familyName {
            fullName = "\(givenName) \(familyName)"
        } else if let givenName = credential.fullName?.givenName {
            fullName = givenName
        }
        
        // Call the authentication service
        authService.loginWithApple(
            identityToken: identityToken,
            userIdentifier: userIdentifier,
            name: fullName
        )
    }
    
    private func signInWithGoogle() {
        Task {
            do {
                let result = try await googleSignInService.signIn()
                await MainActor.run {
                    authService.loginWithGoogle(
                        idToken: result.idToken,
                        name: result.name,
                        email: result.email
                    )
                }
            } catch {
                await MainActor.run {
                    // prefer the setter API
                    authService.setAuthError(.networkError)
                }
            }
        }
    }
    
    private func statusText(for status: ConnectionStatus) -> String {
        switch status {
        case .connected: return "Connected"
        case .testing: return "Testing"
        case .disconnected: return "Disconnected"
        case .unknown: return "Unknown"
        }
    }
}


// MARK: - Preview

#Preview {
    LoginWithOTPView()
        .environmentObject(AuthenticationService.shared)
}
