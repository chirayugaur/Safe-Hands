import Foundation

// MARK: - API Error

// MARK: - Legacy API Error (DEPRECATED - Use APIError from Services/APIError.swift)
// This enum is kept for backward compatibility but should not be used in new code
// All new error handling should use the comprehensive APIError from Services/APIError.swift

enum LegacyAPIError: Error {
    case network(Error)
    case server(statusCode: Int, message: String?)
    case decoding(Error)
    case invalidRequest(String)
    case unauthorized
    case unknown
    
    var localizedDescription: String {
        switch self {
        case .network(let error):
            return "Network error: \(error.localizedDescription)"
        case .server(let statusCode, let message):
            return message ?? "Server error (status: \(statusCode))"
        case .decoding(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .invalidRequest(let message):
            return "Invalid request: \(message)"
        case .unauthorized:
            return "Unauthorized access"
        case .unknown:
            return "An unknown error occurred"
        }
    }
}

// MARK: - Request Models

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct RegisterRequest: Codable {
    let email: String
    let password: String
    let name: String
    let userType: String
    let childName: String?
    let childAge: Int?
    let childDiagnosis: String?
    let phone: String?
    
    enum CodingKeys: String, CodingKey {
        case email, password, name, phone
        case userType = "user_type"
        case childName = "child_name"
        case childAge = "child_age"
        case childDiagnosis = "child_diagnosis"
    }
}

struct RegisterWithOTPRequest: Codable {
    let email: String
    let password: String
    let name: String
    let userType: String
    let childName: String?
    let childAge: Int?
    let childDiagnosis: String?
    let phone: String?
    
    enum CodingKeys: String, CodingKey {
        case email, password, name, phone
        case userType = "user_type"
        case childName = "child_name"
        case childAge = "child_age"
        case childDiagnosis = "child_diagnosis"
    }
}

struct SendOTPRequest: Codable {
    let email: String
    let purpose: String
}

struct VerifyOTPRequest: Codable {
    let email: String
    let otp: String
    let verificationToken: String
    
    enum CodingKeys: String, CodingKey {
        case email, otp
        case verificationToken = "verification_token"
    }
}

// MARK: - Response Models

struct LoginResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let tokenType: String
    let user: UserResponse
    
    enum CodingKeys: String, CodingKey {
        case user
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case tokenType = "token_type"
    }
}

struct SendOTPResponse: Codable {
    let message: String
    let expiresIn: Int?
    let verificationToken: String
    
    enum CodingKeys: String, CodingKey {
        case message
        case expiresIn = "expires_in"
        case verificationToken = "verification_token"
    }
}

struct VerifyOTPResponse: Codable {
    let verified: Bool
    let message: String?
    let user: UserResponse?
    let accessToken: String?
    let refreshToken: String?
    
    enum CodingKeys: String, CodingKey {
        case verified, message, user
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
    }
}

// MARK: - Resource Response Models

struct ResourceResponse: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let category: String
    let url: String?
    let imageUrl: String?
    let featured: Bool
    let tags: [String]?
    let createdAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id, title, description, category, url, featured, tags
        case imageUrl = "image_url"
        case createdAt = "created_at"
    }
}

