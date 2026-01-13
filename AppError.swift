import Foundation
import os.log

/// Centralized error handling for the Kindred app
enum AppError: Error, LocalizedError, Identifiable {
    case networkError(underlying: Error)
    case authenticationError(underlying: AuthenticationError)
    case validationError(message: String)
    case dataPersistenceError(underlying: Error)
    case unknown(underlying: Error? = nil)
    
    var id: String { localizedDescription }
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .authenticationError(let authError):
            return authError.message
        case .validationError(let message):
            return message
        case .dataPersistenceError(let error):
            return "Failed to save data: \(error.localizedDescription)"
        case .unknown(let error):
            return error?.localizedDescription ?? "An unknown error occurred"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkError:
            return "Please check your internet connection and try again."
        case .authenticationError(let authError):
            switch authError {
            case .invalidCredentials, .invalidOTP:
                return "Please check your credentials and try again."
            case .userAlreadyExists:
                return "An account with this email already exists. Try signing in instead."
            case .otpExpired:
                return "The verification code has expired. Please request a new one."
            default:
                return "Please try again later."
            }
        case .validationError:
            return "Please check your input and try again."
        default:
            return "Please try again later or contact support if the problem persists."
        }
    }
}

// MARK: - Logging

/// Centralized logging for the app
struct AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.kindred.app"
    
    static let auth = Logger(subsystem: subsystem, category: "auth")
    static let network = Logger(subsystem: subsystem, category: "network")
    static let ui = Logger(subsystem: subsystem, category: "ui")
    static let data = Logger(subsystem: subsystem, category: "data")
    
    private init() {}
}

// MARK: - Result Type Aliases

typealias ResultHandler<T> = (Result<T, AppError>) -> Void
