//
//  SafeHandsLoginView.swift
//  Kindred
//
//  Premium Apple-level login screen with Safe Hands branding
//

import SwiftUI

struct SafeHandsLoginView: View {
    @EnvironmentObject var authService: AuthenticationService
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var contentOpacity: Double = 0
    @State private var contentOffset: CGFloat = 30
    
    var body: some View {
        ZStack {
            // Premium Gradient Background
            KindredDesignSystem.Colors.primaryGradient
                .ignoresSafeArea()
                .overlay(
                    // Subtle noise/mesh overlay for texture
                    Rectangle()
                        .fill(.black.opacity(0.05))
                        .blendMode(.overlay)
                )
            
            // Subtle floating particles
            FloatingParticles()
            
            // Main Content with balanced spacing
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 80)
                
                // Embracing Hands Icon
                EmbracingHandsIcon()
                    .frame(height: 140)
                
                // Tight spacing to hero text
                Spacer()
                    .frame(height: 32)
                
                // Premium Typography Section
                PremiumTypography()
                
                // Spacing before buttons
                Spacer()
                    .frame(height: 50)
                
                // Action Buttons
                PremiumActionButtons(
                    isLoading: $isLoading,
                    onSignIn: handleSignIn,
                    onCreateAccount: handleCreateAccount,
                    onContinueAsGuest: handleGuestLogin
                )
                
                Spacer()
            }
            .padding(.horizontal, 32)
            .opacity(contentOpacity)
            .offset(y: contentOffset)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) {
                contentOpacity = 1
                contentOffset = 0
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Actions
    
    private func handleSignIn() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            authService.quickDemoLogin()
            isLoading = false
        }
    }
    
    private func handleCreateAccount() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            authService.quickDemoLogin()
            isLoading = false
        }
    }
    
    private func handleGuestLogin() {
        authService.quickDemoLogin()
    }
}

// MARK: - Embracing Hands Icon
struct EmbracingHandsIcon: View {
    @State private var isAnimating = false
    @State private var handsSpread: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Soft glow background
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.25),
                            Color.white.opacity(0.1),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 30,
                        endRadius: 100
                    )
                )
                .frame(width: 200, height: 200)
                .blur(radius: 15)
                .scaleEffect(isAnimating ? 1.05 : 0.95)
                .animation(
                    Animation.easeInOut(duration: 3)
                        .repeatForever(autoreverses: true),
                    value: isAnimating
                )
            
            // Embracing hands - spread outward and upward
            HStack(spacing: 60 + handsSpread) {
                // Left hand
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color.white.opacity(0.85)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .rotationEffect(.degrees(-15))
                    .shadow(color: .white.opacity(0.6), radius: 15)
                    .offset(y: -10)
                
                // Right hand
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color.white.opacity(0.85)],
                            startPoint: .topTrailing,
                            endPoint: .bottomLeading
                        )
                    )
                    .rotationEffect(.degrees(15))
                    .shadow(color: .white.opacity(0.6), radius: 15)
                    .offset(y: -10)
            }
        }
        .onAppear {
            isAnimating = true
            withAnimation(.easeOut(duration: 1.5).delay(0.3)) {
                handsSpread = 20
            }
        }
    }
}

// MARK: - Premium Typography (Balanced & Beautiful)
struct PremiumTypography: View {
    @State private var textOpacity: Double = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Hero Text: "Safe Hands" - Elegant size
            Text("Safe Hands")
                .font(KindredDesignSystem.Fonts.dragonTitle(size: 48))
                .tracking(-0.5)
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.15), radius: 15, x: 0, y: 8)
                .multilineTextAlignment(.center)
                .opacity(textOpacity)
            
            // Tight spacing to subheading
            Spacer()
                .frame(height: 16)
            
            // Subheading - Single line, elegant
            Text("Supporting Families Through Every Step")
                .font(.system(size: 20, weight: .medium, design: .default))
                .tracking(0.2)
                .foregroundColor(.white.opacity(0.90))
                .multilineTextAlignment(.center)
                .opacity(textOpacity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1).delay(0.5)) {
                textOpacity = 1
            }
        }
    }
}

// MARK: - Premium Action Buttons (Apple-level)
struct PremiumActionButtons: View {
    @Binding var isLoading: Bool
    let onSignIn: () -> Void
    let onCreateAccount: () -> Void
    let onContinueAsGuest: () -> Void
    @State private var buttonsOpacity: Double = 0
    @State private var buttonsOffset: CGFloat = 20
    
    var body: some View {
        VStack(spacing: 14) {
            // Primary Button - Sign In
            Button(action: onSignIn) {
                HStack(spacing: 12) {
                    if isLoading {
                        ProgressView()
                            .tint(KindredDesignSystem.Colors.textDark)
                    } else {
                        Text("Sign In")
                            .font(KindredDesignSystem.Fonts.heading(size: 19))
                            .foregroundColor(KindredDesignSystem.Colors.textDark)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(ScaleButtonStyle())
            .disabled(isLoading)
            
            // Secondary Button - Create Account
            Button(action: onCreateAccount) {
                Text("Create Account")
                    .font(KindredDesignSystem.Fonts.heading(size: 19))
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .glassCard(cornerRadius: 16) // The Design System Magic
                    .foregroundColor(.white)
            }
            .buttonStyle(ScaleButtonStyle())
            .disabled(isLoading)
            
            // Tertiary Button - Guest
            Button(action: onContinueAsGuest) {
                HStack(spacing: 8) {
                    Text("Continue as Guest")
                        .font(KindredDesignSystem.Fonts.body(size: 17))
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.white.opacity(0.8))
                .padding(.top, 12)
            }
            .buttonStyle(ScaleButtonStyle())
            .disabled(isLoading)
        }
        .opacity(buttonsOpacity)
        .offset(y: buttonsOffset)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.8)) {
                buttonsOpacity = 1
                buttonsOffset = 0
            }
        }
    }
}

// MARK: - Floating Particles (Subtle)
struct FloatingParticles: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            ForEach(0..<12) { index in
                Circle()
                    .fill(Color.white.opacity(0.06))
                    .frame(width: CGFloat.random(in: 8...20))
                    .position(
                        x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                        y: animate ? -50 : UIScreen.main.bounds.height + 50
                    )
                    .animation(
                        Animation.linear(duration: Double.random(in: 15...25))
                            .repeatForever(autoreverses: false)
                            .delay(Double.random(in: 0...8)),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
    }
}

// MARK: - Previews
#Preview {
    SafeHandsLoginView()
        .environmentObject(AuthenticationService.shared)
}

#Preview("Dark Mode") {
    SafeHandsLoginView()
        .environmentObject(AuthenticationService.shared)
        .preferredColorScheme(.dark)
}
