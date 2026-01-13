import Foundation

// MARK: - API Error Models

/// Represents an error response from the backend API
struct APIErrorResponse: Codable {
    let detail: String?
    let message: String?
    let error: String?
    let code: String?
    
    /// Get the primary error message
    var primaryMessage: String {
        return detail ?? message ?? error ?? "Unknown error"
    }
}

/// Detailed API error types for better error handling
enum APIError: Error, LocalizedError {
    case emailNotFound
    case emailAlreadyExists
    case invalidOTP
    case otpExpired
    case rateLimited(seconds: Int)
    case serverError(String)
    case networkError
    case invalidCredentials
    case weakPassword
    case validationError(String)
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .emailNotFound:
            return "No account found with this email"
        case .emailAlreadyExists:
            return "An account already exists with this email"
        case .invalidOTP:
            return "Invalid verification code"
        case .otpExpired:
            return "Verification code has expired"
        case .rateLimited(let seconds):
            return "Too many attempts. Please wait \(seconds) seconds before trying again"
        case .serverError(let message):
            return "Server error: \(message)"
        case .networkError:
            return "Network connection issue. Please check your internet connection"
        case .invalidCredentials:
            return "Invalid email or password"
        case .weakPassword:
            return "Password must be at least 8 characters with numbers and special characters"
        case .validationError(let message):
            return "Validation error: \(message)"
        case .unknown(let message):
            return message
        }
    }
    
    /// Suggested action for the user
    var suggestedAction: String? {
        switch self {
        case .emailNotFound:
            return "Would you like to create an account?"
        case .emailAlreadyExists:
            return "Try logging in instead"
        case .invalidOTP:
            return "Please check the code and try again"
        case .otpExpired:
            return "Request a new verification code"
        case .rateLimited:
            return "Wait before trying again"
        case .serverError:
            return "Our team has been notified. Please try again later"
        case .networkError:
            return "Check your internet connection and try again"
        case .invalidCredentials:
            return "Check your email and password"
        case .weakPassword:
            return "Use a stronger password"
        case .validationError:
            return "Please correct the highlighted fields"
        case .unknown:
            return "Please try again"
        }
    }
    
    /// Whether this error should trigger a retry
    var shouldRetry: Bool {
        switch self {
        case .networkError, .serverError:
            return true
        case .emailNotFound, .emailAlreadyExists, .invalidOTP, .otpExpired, .rateLimited, .invalidCredentials, .weakPassword, .validationError, .unknown:
            return false
        }
    }
    
    /// Whether this error should show a "Try Again" button
    var showRetryButton: Bool {
        switch self {
        case .networkError, .serverError, .unknown:
            return true
        case .emailNotFound, .emailAlreadyExists, .invalidOTP, .otpExpired, .rateLimited, .invalidCredentials, .weakPassword, .validationError:
            return false
        }
    }
}

// MARK: - Error Parsing Utilities

extension APIError {
    /// Parse an API error from HTTP status code and response data
    static func from(statusCode: Int, data: Data?) -> APIError {
        // Parse the error response if available
        if let data = data,
           let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
            return from(statusCode: statusCode, message: errorResponse.primaryMessage)
        }
        
        // Fallback to status code
        return from(statusCode: statusCode, message: nil)
    }
    
    /// Parse an API error from HTTP status code and message
    static func from(statusCode: Int, message: String?) -> APIError {
        let message = message?.lowercased() ?? ""
        
        switch statusCode {
        case 400:
            if message.contains("email not found") || message.contains("user not found") {
                return .emailNotFound
            } else if message.contains("email already") || message.contains("user already") {
                return .emailAlreadyExists
            } else if message.contains("invalid") && message.contains("otp") {
                return .invalidOTP
            } else if message.contains("expired") {
                return .otpExpired
            } else if message.contains("password") && message.contains("weak") {
                return .weakPassword
            } else if message.contains("invalid credentials") {
                return .invalidCredentials
            } else {
                return .validationError(message)
            }
            
        case 401:
            return .invalidCredentials
            
        case 422:
            // Validation error - extract the specific field error
            if message.contains("email") && message.contains("valid") {
                return .validationError("Please enter a valid email address")
            } else if message.contains("password") {
                return .validationError("Password requirements not met")
            } else {
                return .validationError("Please check your input and try again")
            }
            
        case 429:
            // Try to extract rate limit seconds from message
            let seconds = extractRateLimitSeconds(from: message)
            return .rateLimited(seconds: seconds)
            
        case 500...599:
            return .serverError(message.isEmpty ? "Internal server error" : message)
            
        default:
            return .unknown(message.isEmpty ? "Unknown error (Status: \(statusCode))" : message)
        }
    }
    
    /// Extract rate limit seconds from error message
    private static func extractRateLimitSeconds(from message: String) -> Int {
        // Look for patterns like "wait 60 seconds", "retry after 30", etc.
        let patterns = [
            "wait (\\d+) seconds",
            "retry after (\\d+)",
            "try again in (\\d+)",
            "limit (\\d+) seconds",
            "rate limit.*?(\\d+)",
            "too many.*?(\\d+)"
        ]
        
        for pattern in patterns {
            do {
                let regex = try NSRegularExpression(pattern: pattern, options: .caseInsensitive)
                let range = NSRange(message.startIndex..., in: message)
                if let match = regex.firstMatch(in: message, range: range),
                   let numberRange = Range(match.range(at: 1), in: message),
                   let seconds = Int(String(message[numberRange])),
                   seconds > 0 && seconds <= 3600 { // Reasonable bounds: 1 second to 1 hour
                    return seconds
                }
            } catch {
                // Continue to next pattern if regex fails
                continue
            }
        }
        
        // Default to 60 seconds if we can't parse it
        return 60
    }
}
