import SwiftUI

struct RegisterWithOTPView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authService: AuthenticationService
    
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var userType: UserType = .parent
    
    // Parent-specific fields
    @State private var childName = ""
    @State private var childAge = ""
    @State private var childDiagnosis = ""
    
    @State private var navigateToOTP = false
    @State private var navigateToPasswordEntry = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 25) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "person.crop.circle.badge.plus")
                            .font(.system(size: 60))
                            .foregroundColor(.accentColor)
                        
                        Text("Create Your Account")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Join Kindred to connect with specialists")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Form fields
                    VStack(spacing: 20) {
                        // Name field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Full Name")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            TextField("Enter your full name", text: $name)
                                .textContentType(.name)
                                .autocorrectionDisabled()
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                        }
                        
                        // Email field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email Address")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            TextField("Enter your email", text: $email)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .textContentType(.emailAddress)
                                .autocorrectionDisabled()
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                        }
                        
                        // User Type Selection
                        VStack(alignment: .leading, spacing: 8) {
                            Text("I am a:")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Picker("User Type", selection: $userType) {
                                Text("Parent/Guardian").tag(UserType.parent)
                                Text("Service Provider").tag(UserType.provider)
                            }
                            .pickerStyle(SegmentedPickerStyle())
                        }
                        
                        // Parent-specific fields
                        if userType == .parent {
                            Group {
                                // Child Name field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Child's Name")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    
                                    TextField("Enter child's name", text: $childName)
                                        .textContentType(.name)
                                        .autocorrectionDisabled()
                                        .padding()
                                        .background(Color(.systemGray6))
                                        .cornerRadius(10)
                                }
                                
                                // Child Age field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Child's Age")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    
                                    TextField("Enter child's age", text: $childAge)
                                        .keyboardType(.numberPad)
                                        .padding()
                                        .background(Color(.systemGray6))
                                        .cornerRadius(10)
                                }
                                
                                // Child Diagnosis field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Child's Diagnosis (Optional)")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    
                                    TextField("e.g., Autism, ADHD, Speech Delay", text: $childDiagnosis)
                                        .autocorrectionDisabled()
                                        .padding()
                                        .background(Color(.systemGray6))
                                        .cornerRadius(10)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 25)
                    
                    // Continue button
                    Button(action: sendOTPForRegistration) {
                        HStack {
                            if authService.isLoading {
                                ProgressView()
                                    .scaleEffect(0.9)
                                    .tint(.white)
                                Text("Sending code...")
                            } else {
                                Text("Continue")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(isFormValid && !authService.isLoading ? Color.accentColor : Color.gray)
                        )
                        .foregroundColor(.white)
                    }
                    .disabled(!isFormValid || authService.isLoading)
                    .padding(.horizontal, 25)
                    
                    // Error message
                    if let error = authService.authError {
                        Text(error.errorDescription ?? "An unknown error occurred")
                            .foregroundColor(.red)
                            .font(.subheadline)
                            .padding(.horizontal, 25)
                    }
                    
                    Spacer(minLength: 40)
                    
                    // Login option
                    HStack {
                        Text("Already have an account?")
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        Button("Sign In") {
                            dismiss()
                        }
                        .font(.body)
                        .fontWeight(.semibold)
                        .foregroundColor(.accentColor)
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Register")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToOTP) {
                OTPRegistrationView(
                    email: email,
                    onBackPressed: {
                        navigateToOTP = false
                        authService.resetAuthState()
                    }
                )
                .environmentObject(authService)
            }
            .onChange(of: authService.authState) { _, state in
                switch state {
                case .otpSent(_):
                    navigateToOTP = true
                case .authenticated:
                    dismiss()
                default:
                    break
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        email.isValidEmail &&
        (userType == .provider || !childName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }
    
    private func sendOTPForRegistration() {
        let ageInt = childAge.isEmpty ? nil : Int(childAge)
        
        authService.startRegistrationWithOTP(
            email: email.lowercased().trimmingCharacters(in: .whitespaces),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            userType: userType,
            childName: childName.isEmpty ? nil : childName.trimmingCharacters(in: .whitespacesAndNewlines),
            childAge: ageInt,
            childDiagnosis: childDiagnosis.isEmpty ? nil : childDiagnosis.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}

// MARK: - OTP Registration View (Password Entry + Verification)

struct OTPRegistrationView: View {
    let email: String
    let onBackPressed: () -> Void
    
    @EnvironmentObject var authService: AuthenticationService
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showOTPVerification = false
    
    var body: some View {
        if showOTPVerification {
            OTPRegistrationVerificationView(
                email: email,
                password: password,
                onBackPressed: {
                    showOTPVerification = false
                }
            )
            .environmentObject(authService)
        } else {
            passwordEntryView
        }
    }
    
    private var passwordEntryView: some View {
        VStack(spacing: 30) {
            // Header
            VStack(spacing: 16) {
                Image(systemName: "lock.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.accentColor)
                
                Text("Create Your Password")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Choose a secure password for your account")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 40)
            
            // Password fields
            VStack(spacing: 20) {
                // Password field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Password")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    SecureField("Create a password (min. 8 characters)", text: $password)
                        .textContentType(.newPassword)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                
                // Confirm Password field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Confirm Password")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    SecureField("Confirm your password", text: $confirmPassword)
                        .textContentType(.newPassword)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                    
                    if !password.isEmpty && !confirmPassword.isEmpty && password != confirmPassword {
                        Text("Passwords don't match")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            .padding(.horizontal, 25)
            
            Spacer()
            
            // Continue to OTP button
            Button(action: {
                showOTPVerification = true
            }) {
                Text("Continue to Verification")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isPasswordValid ? Color.accentColor : Color.gray)
                    )
                    .foregroundColor(.white)
            }
            .disabled(!isPasswordValid)
            .padding(.horizontal, 25)
            
            // Back button
            Button(action: onBackPressed) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .font(.body)
                .foregroundColor(.accentColor)
            }
            .padding(.bottom, 20)
        }
        .navigationBarHidden(true)
    }
    
    private var isPasswordValid: Bool {
        password.count >= 8 && password == confirmPassword
    }
}

// MARK: - OTP Registration Verification View

struct OTPRegistrationVerificationView: View {
    let email: String
    let password: String
    let onBackPressed: () -> Void
    
    @EnvironmentObject var authService: AuthenticationService
    @State private var otp = ""
    @State private var timeRemaining = 600
    @State private var timer: Timer?
    @State private var isResending = false
    @State private var lastVerifyAttempt: Date? = nil  // Prevent rapid-fire verification
    @State private var isVerifying = false
    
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
                    .onChange(of: otp) { _, newValue in
                        if newValue.count == 6 && !isVerifying {
                            // Cooldown to prevent rapid-fire verification
                            let now = Date()
                            if let lastAttempt = lastVerifyAttempt,
                               now.timeIntervalSince(lastAttempt) < 2.0 {
                                print("⚠️ Registration verification cooldown active")
                                return
                            }
                            
                            lastVerifyAttempt = now
                            completeRegistration()
                        }
                    }
                
                if let error = authService.authError {
                    Text(error.errorDescription ?? "An unknown error occurred")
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
                
                if timeRemaining <= 0 && !isResending {
                    Button("Resend Code", action: resendOTP)
                        .font(.body)
                        .foregroundColor(.accentColor)
                }
            }
            
            Spacer()
            
            // Create Account Button
            Button(action: completeRegistration) {
                HStack {
                    if authService.isLoading {
                        ProgressView()
                            .scaleEffect(0.9)
                            .tint(.white)
                        Text("Creating Account...")
                    } else {
                        Text("Create Account")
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
            
            Button(action: onBackPressed) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .font(.body)
                .foregroundColor(.accentColor)
            }
            .padding(.bottom, 20)
        }
        .padding(.horizontal, 25)
        .navigationBarHidden(true)
        .onAppear { startTimer() }
        .onDisappear { stopTimer() }
    }
    
    private func completeRegistration() {
        guard otp.count == 6 else { return }
        guard !isVerifying else {
            print("⚠️ Already verifying registration - skipping duplicate")
            return
        }
        
        isVerifying = true
        print("✅ Completing registration for: \(email)")
        authService.verifyOTPAndCompleteAuth(otp: otp, password: password)
        
        // Reset verifying flag after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            isVerifying = false
        }
    }
    
    private func resendOTP() {
        isResending = true
        Task {
            do {
                let _ = try await NetworkService.shared.sendOTPAsync(email: email, purpose: "verification")
                await MainActor.run {
                    timeRemaining = 600
                    startTimer()
                    otp = ""
                    isResending = false
                    authService.authError = nil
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
    RegisterWithOTPView()
        .environmentObject(AuthenticationService.shared)
}
