import SwiftUI
import AuthenticationServices

enum SocialAuthProvider {
    case apple
    case google
    case email
}

struct SocialAuthButton: View {
    let provider: SocialAuthProvider
    let action: () -> Void
    let appleAction: ((ASAuthorizationAppleIDCredential) -> Void)?
    let isLoading: Bool
    
    init(provider: SocialAuthProvider, isLoading: Bool = false, action: @escaping () -> Void) {
        self.provider = provider
        self.isLoading = isLoading
        self.action = action
        self.appleAction = nil
    }
    
    init(provider: SocialAuthProvider, isLoading: Bool = false, appleAction: @escaping (ASAuthorizationAppleIDCredential) -> Void) {
        self.provider = provider
        self.isLoading = isLoading
        self.action = {}
        self.appleAction = appleAction
    }
    
    var body: some View {
        Group {
            switch provider {
            case .apple:
                if let appleAction = appleAction {
                    AppleSignInButtonView(action: appleAction, isLoading: isLoading)
                } else {
                    AppleSignInButtonView(action: { _ in action() }, isLoading: isLoading)
                }
                
            case .google:
                GoogleSignInButton(action: action, isLoading: isLoading)
                
            case .email:
                EmailSignInButton(action: action, isLoading: isLoading)
            }
        }
    }
}

struct AppleSignInButtonView: View {
    let action: (ASAuthorizationAppleIDCredential) -> Void
    let isLoading: Bool
    
    var body: some View {
        if isLoading {
            // Show loading state
            HStack(spacing: 12) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(0.8)
                
                Text("Signing in...")
                    .fontWeight(.semibold)
                    .font(.body)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.black)
            .foregroundColor(.white)
            .cornerRadius(10)
        } else {
            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { result in
                switch result {
                case .success(let authResults):
                    if let appleIDCredential = authResults.credential as? ASAuthorizationAppleIDCredential {
                        action(appleIDCredential)
                    }
                case .failure(let error):
                    print("Apple sign in failed: \(error.localizedDescription)")
                }
            }
            .signInWithAppleButtonStyle(.black)
            .frame(height: 50)
            .cornerRadius(10)
        }
    }
}

struct GoogleSignInButton: View {
    let action: () -> Void
    let isLoading: Bool
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "globe")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Text("Continue with Google")
                    .fontWeight(.semibold)
                    .font(.body)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .disabled(isLoading)
    }
}

struct EmailSignInButton: View {
    let action: () -> Void
    let isLoading: Bool
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "envelope.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Text("Continue with Email")
                    .fontWeight(.semibold)
                    .font(.body)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.gray)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .disabled(isLoading)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        SocialAuthButton(provider: .apple, appleAction: { credential in
            print("Apple sign in tapped with credential: \(credential.user)")
        })
        
        SocialAuthButton(provider: .google) {
            print("Google sign in tapped")
        }
        
        SocialAuthButton(provider: .email) {
            print("Email sign in tapped")
        }
        
        SocialAuthButton(provider: .google, isLoading: true) {
            print("Google sign in loading")
        }
    }
    .padding()
}
