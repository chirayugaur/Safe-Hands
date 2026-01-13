import Foundation
import Combine

/// Client-side rate limiter to prevent hitting backend rate limits
class RateLimiter: ObservableObject {
    static let shared = RateLimiter()
    
    private var requestCounts: [String: [Date]] = [:]
    private let maxRequestsPerMinute = 3
    private let cleanupInterval: TimeInterval = 60 // 1 minute
    
    private init() {
        // Clean up old requests every minute
        Timer.scheduledTimer(withTimeInterval: cleanupInterval, repeats: true) { [weak self] _ in
            self?.cleanupOldRequests()
        }
    }
    
    /// Check if a request is allowed for the given endpoint
    func canMakeRequest(for endpoint: String) -> Bool {
        let now = Date()
        let oneMinuteAgo = now.addingTimeInterval(-60)
        
        // Get existing requests for this endpoint
        let existingRequests = requestCounts[endpoint] ?? []
        
        // Filter out requests older than 1 minute
        let recentRequests = existingRequests.filter { $0 > oneMinuteAgo }
        
        // Update the request count
        requestCounts[endpoint] = recentRequests
        
        // Check if we're under the limit
        return recentRequests.count < maxRequestsPerMinute
    }
    
    /// Record a request for the given endpoint
    func recordRequest(for endpoint: String) {
        let now = Date()
        requestCounts[endpoint, default: []].append(now)
    }
    
    /// Get the time until the next request is allowed
    func timeUntilNextRequest(for endpoint: String) -> TimeInterval? {
        let now = Date()
        let oneMinuteAgo = now.addingTimeInterval(-60)
        
        let existingRequests = requestCounts[endpoint] ?? []
        let recentRequests = existingRequests.filter { $0 > oneMinuteAgo }
        
        if recentRequests.count >= maxRequestsPerMinute {
            // Find the oldest request that will expire
            if let oldestRequest = recentRequests.min() {
                let timeUntilExpiry = oldestRequest.addingTimeInterval(60).timeIntervalSince(now)
                return max(0, timeUntilExpiry)
            }
        }
        
        return nil
    }
    
    /// Get the number of requests remaining in the current window
    func remainingRequests(for endpoint: String) -> Int {
        let now = Date()
        let oneMinuteAgo = now.addingTimeInterval(-60)
        
        let existingRequests = requestCounts[endpoint] ?? []
        let recentRequests = existingRequests.filter { $0 > oneMinuteAgo }
        
        return max(0, maxRequestsPerMinute - recentRequests.count)
    }
    
    /// Clean up old requests to prevent memory leaks
    private func cleanupOldRequests() {
        let now = Date()
        let oneMinuteAgo = now.addingTimeInterval(-60)
        
        for (endpoint, requests) in requestCounts {
            let recentRequests = requests.filter { $0 > oneMinuteAgo }
            if recentRequests.isEmpty {
                requestCounts.removeValue(forKey: endpoint)
            } else {
                requestCounts[endpoint] = recentRequests
            }
        }
    }
    
    /// Reset rate limiting for a specific endpoint (useful for testing or manual override)
    func reset(for endpoint: String) {
        requestCounts.removeValue(forKey: endpoint)
    }
    
    /// Reset all rate limiting
    func resetAll() {
        requestCounts.removeAll()
    }
}

// MARK: - Rate Limiting Publisher Extension

extension Publisher {
    /// Apply rate limiting to a publisher
    func rateLimited(for endpoint: String) -> AnyPublisher<Output, Failure> {
        let rateLimiter = RateLimiter.shared
        
        // Check rate limit before making the request
        guard rateLimiter.canMakeRequest(for: endpoint) else {
            // Rate limited - create a custom error and convert to Failure type
            let timeUntilNext = rateLimiter.timeUntilNextRequest(for: endpoint) ?? 60
            let seconds = Int(timeUntilNext)
            let apiError = APIError.rateLimited(seconds: seconds)
            
            // Convert APIError to the publisher's Failure type
            // Since Failure conforms to Error, we can cast APIError to Failure
            let error = apiError as! Failure
            return Fail(error: error).eraseToAnyPublisher()
        }
        
        // Record the request and continue with the original publisher
        rateLimiter.recordRequest(for: endpoint)
        return self.eraseToAnyPublisher()
    }
}
