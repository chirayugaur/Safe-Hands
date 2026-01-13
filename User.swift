import Foundation

struct User: Codable, Identifiable {
    enum UserType: String, Codable {
        case parent
        case provider
        case admin
    }
    
    var id: String
    var name: String
    var email: String
    var phoneNumber: String
    var userType: UserType
    var location: String
    var profileImageURL: String?
    var createdAt: Date
    var lastActive: Date
    
    // OAuth provider information
    var authProvider: String? // "email", "apple", "google"
    var oauthUserId: String? // Apple user ID or Google user ID
    
    // Child information (for parents)
    var childInfo: ChildInfo?
    
    init(id: String = UUID().uuidString, 
         name: String, 
         email: String, 
         phoneNumber: String, 
         userType: UserType, 
         location: String, 
         profileImageURL: String? = nil,
         authProvider: String? = "email",
         oauthUserId: String? = nil,
         childInfo: ChildInfo? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.phoneNumber = phoneNumber
        self.userType = userType
        self.location = location
        self.profileImageURL = profileImageURL
        self.authProvider = authProvider
        self.oauthUserId = oauthUserId
        self.createdAt = Date()
        self.lastActive = Date()
        self.childInfo = childInfo
    }
    
    // Convert from API response
    init(from userResponse: UserResponse) {
        self.id = userResponse.id ?? UUID().uuidString
        self.name = userResponse.name
        self.email = userResponse.email
        self.phoneNumber = userResponse.phone ?? ""
        self.userType = UserType(rawValue: userResponse.userType) ?? .parent
        self.location = "" // Not provided by API yet
        self.profileImageURL = nil
        self.authProvider = "email" // Default to email for API responses
        self.oauthUserId = nil
        self.createdAt = Date()
        self.lastActive = Date()
        
        // Handle child info if present
        if let childName = userResponse.childName {
            self.childInfo = ChildInfo(
                name: childName,
                age: userResponse.childAge ?? 0,
                diagnosis: userResponse.childDiagnosis ?? ""
            )
        } else {
            self.childInfo = nil
        }
    }
}

enum UserType: String, Codable, CaseIterable {
    case parent
    case provider
    case admin
}