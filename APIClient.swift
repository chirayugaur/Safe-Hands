import Foundation

/// Standardized API client for handling all network requests with async/await
final class APIClient {
    static let shared = APIClient()
    
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        return decoder
    }()
    
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        return encoder
    }()
    
    private init() {}
    
    // MARK: - Generic Request Method
    
    /// Send a request and decode the response to the specified type
    /// - Parameter request: URLRequest to send
    /// - Returns: Decoded response of type T
    /// - Throws: APIError for various failure scenarios
    func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.unknown("Unknown response type")
            }
            
            // Handle different HTTP status codes
            switch httpResponse.statusCode {
            case 200...299:
                // Success - decode and return
                do {
                    let decoded = try decoder.decode(T.self, from: data)
                    return decoded
                } catch {
                    throw APIError.unknown("Failed to decode response: \(error.localizedDescription)")
                }
                
            case 401:
                throw APIError.invalidCredentials
                
            case 400...499:
                // Client error - try to extract message from response
                let message = extractErrorMessage(from: data)
                throw APIError.validationError(message ?? "Client error")
                
            case 500...599:
                // Server error
                let message = extractErrorMessage(from: data)
                throw APIError.serverError(message ?? "Server error")
                
            default:
                let message = extractErrorMessage(from: data)
                throw APIError.serverError(message ?? "Server error")
            }
            
        } catch let error as APIError {
            // Re-throw API errors as-is
            throw error
        } catch {
            // Wrap other errors (network, URLSession, etc.) as network errors
            throw APIError.networkError
        }
    }
    
    // MARK: - Request Builders
    
    /// Create a URLRequest with JSON body
    /// - Parameters:
    ///   - url: Target URL
    ///   - method: HTTP method (GET, POST, etc.)
    ///   - body: Encodable body to send as JSON
    ///   - headers: Additional headers to include
    /// - Returns: Configured URLRequest
    func buildRequest<T: Encodable>(
        url: URL,
        method: String = "GET",
        body: T? = nil,
        headers: [String: String] = [:]
    ) throws -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add custom headers
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // Encode body if provided
        if let body = body {
            do {
                request.httpBody = try encoder.encode(body)
            } catch {
                throw APIError.validationError("Failed to encode request body")
            }
        }
        
        return request
    }
    
    /// Create a URLRequest with authentication token
    /// - Parameters:
    ///   - url: Target URL
    ///   - method: HTTP method
    ///   - body: Encodable body
    ///   - token: Bearer token for authentication
    /// - Returns: Configured URLRequest with Authorization header
    func buildAuthenticatedRequest<T: Encodable>(
        url: URL,
        method: String = "GET",
        body: T? = nil,
        token: String
    ) throws -> URLRequest {
        let headers = ["Authorization": "Bearer \(token)"]
        return try buildRequest(url: url, method: method, body: body, headers: headers)
    }
    
    /// Create a URLRequest with authentication token (no body)
    /// - Parameters:
    ///   - url: Target URL
    ///   - method: HTTP method
    ///   - token: Bearer token for authentication
    /// - Returns: Configured URLRequest with Authorization header
    func buildAuthenticatedRequest(
        url: URL,
        method: String = "GET",
        token: String
    ) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }
    
    // MARK: - Helper Methods
    
    /// Extract error message from response data
    /// - Parameter data: Response data
    /// - Returns: Error message if found, nil otherwise
    private func extractErrorMessage(from data: Data) -> String? {
        // Try to decode as a standard error response
        struct ErrorResponse: Codable {
            let detail: String?
            let message: String?
        }
        
        guard let errorResponse = try? decoder.decode(ErrorResponse.self, from: data) else {
            // Try to decode as plain string
            return String(data: data, encoding: .utf8)
        }
        
        return errorResponse.detail ?? errorResponse.message
    }
}
