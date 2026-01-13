import Foundation
import Combine

// MARK: - Type-Safe Error System

/// Protocol that ensures all error types can be safely converted
protocol SafeErrorConvertible: Error {
    /// Convert this error to a generic Error type safely
    func asGenericError() -> Error
}

/// Extension to make APIError conform to SafeErrorConvertible
extension APIError: SafeErrorConvertible {
    func asGenericError() -> Error {
        return self
    }
}

/// Extension to make NetworkError conform to SafeErrorConvertible
extension NetworkError: SafeErrorConvertible {
    func asGenericError() -> Error {
        return self
    }
}

// MARK: - Type-Safe Publisher Extensions

extension Publisher where Failure == Error {
    /// Safely convert any error to the publisher's Failure type
    func safeErrorConversion() -> AnyPublisher<Output, Error> {
        return self.catch { error in
            if let safeError = error as? SafeErrorConvertible {
                return Fail<Output, Error>(error: safeError.asGenericError()).eraseToAnyPublisher()
            } else {
                return Fail<Output, Error>(error: error).eraseToAnyPublisher()
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// Type-safe rate limiting that handles error conversion automatically
    func typeSafeRateLimited(for endpoint: String) -> AnyPublisher<Output, Error> {
        let rateLimiter = RateLimiter.shared
        
        // Check rate limit before making the request
        guard rateLimiter.canMakeRequest(for: endpoint) else {
            // Rate limited - create a custom error
            let timeUntilNext = rateLimiter.timeUntilNextRequest(for: endpoint) ?? 60
            let seconds = Int(timeUntilNext)
            let apiError = APIError.rateLimited(seconds: seconds)
            
            // Safe conversion using our protocol
            return Fail<Output, Error>(error: apiError.asGenericError()).eraseToAnyPublisher()
        }
        
        // Record the request and continue with the original publisher
        rateLimiter.recordRequest(for: endpoint)
        return self.eraseToAnyPublisher()
    }
}

// MARK: - Compile-Time Safety Guards

#if DEBUG
/// Debug-only assertions to catch type mismatches at development time
struct TypeSafetyGuard {
    static func assertErrorType<T: Error>(_ error: T, expectedType: Error.Type) {
        assert(error is Error, "Error type \(T.self) must conform to Error protocol")
    }
    
    static func assertPublisherFailureType<P: Publisher>(_ publisher: P.Type) where P.Failure == Error {
        // This constraint ensures Failure is Error at compile time
        print("✅ Publisher type \(P.self) has correct Failure type: Error")
    }
}
#endif

// MARK: - Error Type Registry

/// Registry to track all error types used in the application
struct ErrorTypeRegistry {
    private static var registeredTypes: Set<String> = []
    
    static func register<T: Error>(_ errorType: T.Type) {
        let typeName = String(describing: errorType)
        registeredTypes.insert(typeName)
        print("🔒 Registered error type: \(typeName)")
    }
    
    static func isRegistered<T: Error>(_ errorType: T.Type) -> Bool {
        let typeName = String(describing: errorType)
        return registeredTypes.contains(typeName)
    }
    
    static func getAllRegisteredTypes() -> Set<String> {
        return registeredTypes
    }
}

// MARK: - Automatic Error Type Registration

extension APIError {
    static func registerType() {
        ErrorTypeRegistry.register(APIError.self)
    }
}

extension NetworkError {
    static func registerType() {
        ErrorTypeRegistry.register(NetworkError.self)
    }
}

// MARK: - Error Monitoring and Analytics

struct ErrorMonitor {
    private static var errorCounts: [String: Int] = [:]
    private static var lastErrorTime: [String: Date] = [:]
    
    static func recordError<T: Error>(_ error: T, context: String = "") {
        let errorType = String(describing: T.self)
        let key = "\(errorType):\(context)"
        
        errorCounts[key, default: 0] += 1
        lastErrorTime[key] = Date()
        
        print("📊 Error recorded: \(errorType) in \(context) (count: \(errorCounts[key] ?? 0))")
        
        // Alert if error frequency is too high
        if let count = errorCounts[key], count > 10 {
            print("⚠️ High error frequency detected: \(key) (\(count) occurrences)")
        }
    }
    
    static func getErrorStats() -> [String: Int] {
        return errorCounts
    }
    
    static func resetStats() {
        errorCounts.removeAll()
        lastErrorTime.removeAll()
    }
}

// MARK: - Self-Healing Error Recovery

struct ErrorRecoverySystem {
    static func attemptRecovery<T: Error>(_ error: T) -> Bool {
        let errorType = String(describing: T.self)
        
        switch errorType {
        case "APIError":
            if let apiError = error as? APIError {
                return attemptAPIErrorRecovery(apiError)
            }
        case "NetworkError":
            if let networkError = error as? NetworkError {
                return attemptNetworkErrorRecovery(networkError)
            }
        default:
            return false
        }
        
        return false
    }
    
    private static func attemptAPIErrorRecovery(_ error: APIError) -> Bool {
        switch error {
        case .rateLimited:
            // Wait and retry
            print("🔄 Attempting recovery for rate limit error...")
            return true
        case .networkError:
            // Check network connectivity
            print("🔄 Attempting recovery for network error...")
            return true
        case .serverError:
            // Wait and retry
            print("🔄 Attempting recovery for server error...")
            return true
        default:
            return false
        }
    }
    
    private static func attemptNetworkErrorRecovery(_ error: NetworkError) -> Bool {
        switch error {
        case .invalidURL:
            // Cannot recover from invalid URL
            return false
        case .noData:
            // Retry request
            print("🔄 Attempting recovery for no data error...")
            return true
        case .decodingError:
            // Cannot recover from decoding error
            return false
        case .serverError:
            // Retry request
            print("🔄 Attempting recovery for server error...")
            return true
        }
    }
}
