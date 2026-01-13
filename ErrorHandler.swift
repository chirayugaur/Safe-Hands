import Foundation

struct SimpleError: Error {
    let message: String
}

final class ErrorHandler {
    static let shared = ErrorHandler()
    private init() {}

    /// Accepts native Error
    func networkError(_ error: Error) {
        // Example handling: log, show toast, or map to a user-facing message
        #if DEBUG
        print("[NetworkError] \(error.localizedDescription)")
        #endif

        // TODO: map error to UI-friendly text and present via your global toast/alert system
    }

    /// Keep existing API (if other code uses String)
    func networkError(_ message: String) {
        networkError(SimpleError(message: message))
    }
}