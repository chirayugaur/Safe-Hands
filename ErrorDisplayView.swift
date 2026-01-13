import SwiftUI

struct ErrorDisplayView: View {
    let error: AuthenticationError
    let onRetry: (() -> Void)?
    let onAction: (() -> Void)?
    
    @State private var countdown: Int = 0
    @State private var timer: Timer?
    
    init(error: AuthenticationError, onRetry: (() -> Void)? = nil, onAction: (() -> Void)? = nil) {
        self.error = error
        self.onRetry = onRetry
        self.onAction = onAction
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Error icon and message
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: errorIcon)
                    .foregroundColor(errorColor)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(error.message)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    if let suggestedAction = error.suggestedAction {
                        Text(suggestedAction)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                }
                
                Spacer()
            }
            
            // Action buttons
            HStack(spacing: 12) {
                // Primary action button
                if let onAction = onAction, shouldShowActionButton {
                    Button(action: onAction) {
                        Text(actionButtonText)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(actionButtonColor)
                            .cornerRadius(8)
                    }
                }
                
                // Retry button
                if error.showRetryButton, let onRetry = onRetry {
                    Button(action: onRetry) {
                        HStack(spacing: 4) {
                            if countdown > 0 {
                                Text("Retry in \(countdown)s")
                            } else {
                                Text("Try Again")
                            }
                        }
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(countdown > 0 ? Color.gray : Color.blue)
                        .cornerRadius(8)
                    }
                    .disabled(countdown > 0)
                }
            }
        }
        .padding(16)
        .background(errorBackgroundColor)
        .cornerRadius(12)
        .onAppear {
            startCountdownIfNeeded()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    // MARK: - Computed Properties
    
    private var errorIcon: String {
        switch error {
        case .emailNotFound:
            return "person.crop.circle.badge.exclamationmark"
        case .userAlreadyExists:
            return "person.crop.circle.badge.checkmark"
        case .invalidOTP, .otpExpired:
            return "key.slash"
        case .rateLimited:
            return "clock.badge.exclamationmark"
        case .networkError:
            return "wifi.slash"
        case .serverError:
            return "exclamationmark.triangle"
        case .invalidCredentials:
            return "person.crop.circle.badge.xmark"
        case .weakPassword:
            return "lock.shield"
        case .validationError:
            return "exclamationmark.circle"
        case .unknown:
            return "questionmark.circle"
        }
    }
    
    private var errorColor: Color {
        switch error {
        case .emailNotFound, .userAlreadyExists:
            return .orange
        case .invalidOTP, .otpExpired, .invalidCredentials, .weakPassword, .validationError:
            return .red
        case .rateLimited:
            return .yellow
        case .networkError, .serverError, .unknown:
            return .red
        }
    }
    
    private var errorBackgroundColor: Color {
        switch error {
        case .emailNotFound, .userAlreadyExists:
            return Color.orange.opacity(0.1)
        case .invalidOTP, .otpExpired, .invalidCredentials, .weakPassword, .validationError:
            return Color.red.opacity(0.1)
        case .rateLimited:
            return Color.yellow.opacity(0.1)
        case .networkError, .serverError, .unknown:
            return Color.red.opacity(0.1)
        }
    }
    
    private var shouldShowActionButton: Bool {
        switch error {
        case .emailNotFound, .userAlreadyExists:
            return true
        case .invalidOTP, .otpExpired, .invalidCredentials, .weakPassword, .validationError, .rateLimited, .networkError, .serverError, .unknown:
            return false
        }
    }
    
    private var actionButtonText: String {
        switch error {
        case .emailNotFound:
            return "Create Account"
        case .userAlreadyExists:
            return "Login Instead"
        default:
            return "Action"
        }
    }
    
    private var actionButtonColor: Color {
        switch error {
        case .emailNotFound:
            return .green
        case .userAlreadyExists:
            return .blue
        default:
            return .blue
        }
    }
    
    // MARK: - Countdown Logic
    
    private func startCountdownIfNeeded() {
        if case .rateLimited(let seconds) = error {
            countdown = seconds
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                if countdown > 0 {
                    countdown -= 1
                } else {
                    timer?.invalidate()
                    timer = nil
                }
            }
        }
    }
}

// MARK: - Preview

struct ErrorDisplayView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            ErrorDisplayView(
                error: .emailNotFound,
                onRetry: nil,
                onAction: { print("Create account tapped") }
            )
            
            ErrorDisplayView(
                error: .rateLimited(seconds: 30),
                onRetry: { print("Retry tapped") },
                onAction: nil
            )
            
            ErrorDisplayView(
                error: .networkError,
                onRetry: { print("Retry tapped") },
                onAction: nil
            )
        }
        .padding()
    }
}
