//
//  KindredApp.swift
//  Kindred
//
//  Created by chirayu gaur on 17/10/25.
//

import SwiftUI

@main
struct KindredApp: App {
    // MARK: - Properties
    
    @StateObject private var authService = AuthenticationService.shared
    @StateObject private var providerVM = ProviderViewModel()
    @StateObject private var resourceVM = ResourceViewModel()
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    // For demo purposes - set to false to show login screen
    private let enableDemoMode = false
    
    // MARK: - Body
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authService.isAuthenticated {
                    MainTabView()
                        .environmentObject(authService)
                        .environmentObject(providerVM)
                        .environmentObject(resourceVM)
                } else {
                    SafeHandsLoginView()
                        .environmentObject(authService)
                }
            }
            .preferredColorScheme(isDarkMode ? .dark : .light)
            .onAppear {
                // Auto-login disabled for demo presentation
                // if enableDemoMode && !authService.isAuthenticated {
                //     authService.quickDemoLogin()
                // }
            }
            .onOpenURL { url in
                #if canImport(GoogleSignIn)
                GIDSignIn.sharedInstance.handle(url)
                #endif
            }
        }
    }
}
