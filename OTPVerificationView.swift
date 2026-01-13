import SwiftUI

struct OTPVerificationView: View {
    let email: String
    let purpose: String
    let onOTPVerified: () -> Void
    let onBackPressed: () -> Void
    
    @EnvironmentObject var authService: AuthenticationService
    @State private var otp = ""
    @State private var timeRemaining = 600 // 10 minutes
    @State private var timer: Timer?
    @State private var isResending = false
    @State private var lastVerifyAttempt: Date? = nil  // Track last verification attempt
    @State private var isVerifying = false  // Prevent multiple simultaneous verifications
    @State private var hasVerified = false  // Once true, prevents any further verification attempts
    
    var body: some View {
        VStack(spacing: 30) {
            // Header
            VStack(spacing: 16) {
                Image(systemName: "envelope.circle.fill")
                    .font(.system(size: 70))
                    .foregroundColor(.accentColor)
                
                Text("Enter Verification Code")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("We sent a 6-digit code to")
                    .font(.body)
                    .foregroundColor(.secondary)
                
                Text(email)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            .multilineTextAlignment(.center)
            .padding(.top, 40)
            
            // OTP Input
            VStack(spacing: 20) {
                OTPInputView(otp: $otp)
                
                // Auto-verify when complete (single-use with atomic flag)
                .onChange(of: otp) { _, newValue in
                    if newValue.count == 6 && !hasVerified && !isVerifying {
                        // Only auto-verify if at least 2 seconds passed since last attempt
                        let now = Date()
                        if let lastAttempt = lastVerifyAttempt,
                           now.timeIntervalSince(lastAttempt) < 2.0 {
                            print("⚠️ Verification cooldown active - preventing rapid attempts")
                            return
                        }
                        
                        lastVerifyAttempt = now
                        verifyOTP()
                    } else if hasVerified {
                        print("🔒 Verification already completed - ignoring duplicate onChange trigger")
                    }
                }
                
                // Error message
                if let error = authService.authError {
                    Text(error.message)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }
            }
            
            // Timer and Resend
            VStack(spacing: 16) {
                if timeRemaining > 0 {
                    Text("Code expires in \(formatTime(timeRemaining))")
                        .font(.body)
                        .foregroundColor(.secondary)
                } else {
                    Text("Code expired")
                        .font(.body)
                        .foregroundColor(.red)
                }
                
                if timeRemaining <= 0 || isResending {
                    Button(action: resendOTP) {
                        HStack(spacing: 8) {
                            if isResending {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .tint(.accentColor)
                                Text("Sending...")
                            } else {
                                Image(systemName: "arrow.clockwise")
                                Text("Resend Code")
                            }
                        }
                        .font(.body)
                        .foregroundColor(.accentColor)
                    }
                    .disabled(isResending)
                }
            }
            
            Spacer()
            
            // Verify Button
            Button(action: verifyOTP) {
                HStack {
                    if authService.isLoading {
                        ProgressView()
                            .scaleEffect(0.9)
                            .tint(.white)
                        Text("Verifying...")
                    } else {
                        Text("Verify Code")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(otp.count == 6 && !authService.isLoading ? Color.accentColor : Color.gray)
                )
                .foregroundColor(.white)
            }
            .disabled(otp.count != 6 || authService.isLoading)
            .padding(.horizontal, 25)
            
            // Back link
            Button(action: onBackPressed) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text("Back to email")
                }
                .font(.body)
                .foregroundColor(.accentColor)
            }
            .padding(.bottom, 20)
        }
        .padding(.horizontal, 25)
        .navigationBarHidden(true)
        .onAppear {
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
        .onChange(of: authService.authState) { _, state in
            switch state {
            case .otpVerified(_), .authenticated:
                onOTPVerified()
            default:
                break
            }
        }
    }
    
    private func verifyOTP() {
        guard otp.count == 6 else { return }
        
        // CRITICAL: Check both flags - once verified, NEVER verify again
        guard !hasVerified else {
            print("🔒 OTP already verified - preventing duplicate verification")
            return
        }
        
        guard !isVerifying else {
            print("⚠️ Already verifying - skipping duplicate request")
            return
        }
        
        // ATOMIC FLAG SET - Once set, this prevents any future verification attempts
        hasVerified = true
        isVerifying = true
        
        // Let AuthenticationService handle the verification
        if authService.pendingUserData != nil {
            // This is registration flow - need password
            // This will be handled by the RegisterWithOTPView
            hasVerified = false  // Reset for registration flow
            isVerifying = false
        } else {
            // This is login flow
            print("✅ Attempting OTP verification for: \(email) [SINGLE ATTEMPT]")
            authService.verifyOTPAndCompleteAuth(otp: otp)
            
            // Only reset isVerifying on error (after auth service completes)
            // hasVerified stays TRUE to permanently prevent re-entry
            Task {
                // Wait for auth to complete
                try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
                
                // If still not authenticated after 2 seconds, allow retry
                if !authService.isAuthenticated && authService.authError != nil {
                    await MainActor.run {
                        print("⚠️ Verification failed - allowing retry")
                        isVerifying = false
                        hasVerified = false  // Allow retry on error
                    }
                } else {
                    print("✅ Verification succeeded or in progress - preventing retry")
                }
            }
        }
    }
    
    private func resendOTP() {
        isResending = true
        
        Task {
            do {
                let _ = try await NetworkService.shared.sendOTPAsync(email: email, purpose: purpose)
                await MainActor.run {
                    timeRemaining = 600
                    startTimer()
                    otp = ""
                    isResending = false
                    authService.authError = nil
                    // Reset verification flags for new OTP
                    hasVerified = false
                    isVerifying = false
                    lastVerifyAttempt = nil
                }
            } catch {
                await MainActor.run {
                    isResending = false
                    authService.authError = .networkError
                }
            }
        }
    }
    
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                stopTimer()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
}

// MARK: - Preview

#Preview {
    OTPVerificationView(
        email: "user@example.com",
        purpose: "verification",
        onOTPVerified: { print("OTP Verified") },
        onBackPressed: { print("Back Pressed") }
    )
    .environmentObject(AuthenticationService.shared)
}