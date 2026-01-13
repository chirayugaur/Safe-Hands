import Foundation
import Combine
import UIKit

#if canImport(GoogleSignIn)
import GoogleSignIn
#endif

struct GoogleSignInResult {
    let idToken: String
    let name: String
    let email: String
    let userID: String
}

class GoogleSignInService: ObservableObject {
    // Client ID will be automatically read from GoogleService-Info.plist
    
    func signIn() async throws -> GoogleSignInResult {
        #if canImport(GoogleSignIn)
        guard let presentingViewController = await getRootViewController() else {
            throw GoogleSignInError.noPresentingViewController
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController) { result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let user = result?.user,
                      let idToken = user.idToken?.tokenString else {
                    continuation.resume(throwing: GoogleSignInError.missingIdToken)
                    return
                }
                
                let googleResult = GoogleSignInResult(
                    idToken: idToken,
                    name: user.profile?.name ?? "",
                    email: user.profile?.email ?? "",
                    userID: user.userID ?? ""
                )
                
                continuation.resume(returning: googleResult)
            }
        }
        #else
        throw GoogleSignInError.signInFailed
        #endif
    }
    
    func signOut() {
        #if canImport(GoogleSignIn)
        GIDSignIn.sharedInstance.signOut()
        #endif
    }
    
    private func getRootViewController() async -> UIViewController? {
        await MainActor.run {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = windowScene.windows.first else {
                return nil
            }
            return window.rootViewController
        }
    }
}

// MARK: - Google Sign In Errors

enum GoogleSignInError: Error, LocalizedError {
    case noPresentingViewController
    case missingIdToken
    case signInFailed
    
    var errorDescription: String? {
        switch self {
        case .noPresentingViewController:
            return "No presenting view controller found"
        case .missingIdToken:
            return "Missing ID token from Google"
        case .signInFailed:
            return "Google sign in failed"
        }
    }
}
