import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authService: AuthenticationService
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isShowingDemoAlert = false
    
    // Local computed binding to show an alert when authError is non-nil
    private var showingAuthErrorBinding: Binding<Bool> {
        Binding<Bool>(
            get: { authService.authError != nil },
            set: { newValue in
                if !newValue {
                    // Clear the error when alert dismissed — use setter method or direct assign
                    authService.setAuthError(nil)
                }
            }
        )
    }
    
    private var currentAuthErrorMessage: String {
        authService.authError?.localizedDescription ?? "An unknown error occurred"
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // App Logo/Icon
            Image(systemName: "heart.circle.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(.blue)
                .padding(.top, 50)
            
            Text("Welcome to Kindred")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 30)
            
            // Email Field
            VStack(alignment: .leading) {
                Text("Email")
                    .font(.headline)
                TextField("Enter your email", text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
            }
            .padding(.horizontal)
            
            // Password Field
            VStack(alignment: .leading) {
                Text("Password")
                    .font(.headline)
                SecureField("Enter your password", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            .padding(.horizontal)
            
            // Login Button
            Button(action: {
                // For demo purposes, we'll use the quick demo login
                authService.quickDemoLogin()
            }) {
                if authService.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                } else {
                    Text("Login")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal)
            .disabled(authService.isLoading)
            
            // Demo Login Button
            Button(action: {
                isShowingDemoAlert = true
            }) {
                Text("Try Demo")
                    .font(.subheadline)
                    .foregroundColor(.blue)
            }
            .padding(.top, 10)
            
            Spacer()
            
            // Sign Up Link
            HStack {
                Text("Don't have an account?")
                    .foregroundColor(.gray)
                
                Button(action: {
                    // For demo, just use the demo login
                    authService.quickDemoLogin()
                }) {
                    Text("Sign Up")
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }
            .padding(.bottom, 30)
        }
        .padding()
        // Demo Alert (keeps same behavior)
        .alert(isPresented: $isShowingDemoAlert) {
            Alert(
                title: Text("Demo Mode"),
                message: Text("You're about to enter demo mode. This will log you in with a demo account."),
                primaryButton: .default(Text("Continue")) {
                    authService.quickDemoLogin()
                },
                secondaryButton: .cancel()
            )
        }
        // Auth error alert using isPresented binding
        .alert(isPresented: showingAuthErrorBinding) {
            Alert(
                title: Text("Error"),
                message: Text(currentAuthErrorMessage),
                dismissButton: .default(Text("OK")) {
                    // already cleared in binding setter
                }
            )
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(AuthenticationService.shared)
    }
}
