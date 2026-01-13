//
//  ContentView.swift
//  Kindred
//
//  Created by chirayu gaur on 17/10/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject var authService: AuthenticationService
    @StateObject private var userViewModel: UserViewModel
    @State private var isInitialAuthCheckComplete = false
    
    init(authService: AuthenticationService = .shared) {
        _userViewModel = StateObject(wrappedValue: UserViewModel(authService: authService))
    }
    
    var body: some View {
        Group {
            if !isInitialAuthCheckComplete {
                // Splash screen while checking authentication
                SplashView()
            } else if authService.isAuthenticated {
                // Main app content
                MainTabView()
                    .environmentObject(authService)
                    .environmentObject(userViewModel)
                    .transition(.opacity)
            } else {
                // Authentication flow with OTP or demo login
                VStack {
                    LoginWithOTPView()
                        .environmentObject(authService)
                        .transition(.opacity)
                    
                    // Demo login button
                    Button(action: {
                        authService.quickDemoLogin()
                    }) {
                        HStack {
                            Image(systemName: "sparkles")
                            Text("Try Demo")
                        }
                        .padding()
                        .background(Color.blue.opacity(0.2))
                        .foregroundColor(.blue)
                        .cornerRadius(10)
                    }
                    .padding(.top, 20)
                }
            }
        }
        .animation(.default, value: authService.isAuthenticated)
        .onAppear {
            // Give a moment for auth check to complete, then show appropriate screen
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                isInitialAuthCheckComplete = true
            }
        }
    }
}

struct SplashView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "heart.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(Color.accentColor)
                
                Text("Kindred")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Supporting families together")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(0.8)
                    .padding(.top, 20)
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
