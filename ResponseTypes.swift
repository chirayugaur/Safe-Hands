import Foundation

// MARK: - User Response Model
struct UserResponse: Codable, Identifiable {
    let id: String?
    let name: String
    let email: String
    let phone: String?
    let profileImage: String?
    let childName: String?
    let childAge: Int?
    let childDiagnosis: String?
    let userType: String

    enum CodingKeys: String, CodingKey {
        case id, name, email, phone
        case profileImage = "profile_image"
        case childName = "child_name"
        case childAge = "child_age"
        case childDiagnosis = "child_diagnosis"
        case userType = "user_type"
    }
}

// MARK: - Provider Response Models
struct ProviderResponse: Codable, Identifiable {
    let id: String
    let user: UserResponse
    let provider: ProviderDetails
    
    struct ProviderDetails: Codable {
        let id: String
        let specialties: [String]
        let qualifications: [String]
        let experience: Int
        let rating: Double
        let reviewCount: Int
        let services: [String]
        let availability: [AvailabilitySlot]
        let hourlyRate: Double?
        let city: String?
        let verified: Bool
        let bio: String?
        
        enum CodingKeys: String, CodingKey {
            case id, specialties, qualifications, experience, rating, services, availability, bio, verified, city
            case reviewCount = "review_count"
            case hourlyRate = "hourly_rate"
        }
    }
    
    struct AvailabilitySlot: Codable {
        let dayOfWeek: String
        let startTime: String
        let endTime: String
        
        enum CodingKeys: String, CodingKey {
            case dayOfWeek = "day_of_week"
            case startTime = "start_time"
            case endTime = "end_time"
        }
    }
}

// MARK: - Provider Detail Response
struct ProviderDetailResponse: Codable {
    let provider: ProviderResponse
    let reviews: [ReviewResponse]
    let availability: [AvailabilitySlot]
    
    struct ReviewResponse: Codable, Identifiable {
        let id: String
        let userId: String
        let userName: String
        let rating: Int
        let comment: String
        let createdAt: String
        
        enum CodingKeys: String, CodingKey {
            case id, rating, comment
            case userId = "user_id"
            case userName = "user_name"
            case createdAt = "created_at"
        }
    }
    
    struct AvailabilitySlot: Codable {
        let date: String
        let startTime: String
        let endTime: String
        let isBooked: Bool
        
        enum CodingKeys: String, CodingKey {
            case date, startTime, endTime
            case isBooked = "is_booked"
        }
    }
}

// MARK: - Appointment Response Models
struct AppointmentResponse: Codable, Identifiable {
    let id: String
    let appointment: AppointmentDetails
    let provider: ProviderInfo
    let user: UserInfo
    
    struct AppointmentDetails: Codable {
        let id: String
        let providerId: String
        let userId: String
        let serviceType: String
        let appointmentDate: String
        let durationMinutes: Int
        let status: String
        let isRemote: Bool
        let meetingLink: String?
        let notes: String?
        let createdAt: String
        
        enum CodingKeys: String, CodingKey {
            case id, status, notes
            case providerId = "provider_id"
            case userId = "user_id"
            case serviceType = "service_type"
            case appointmentDate = "appointment_date"
            case durationMinutes = "duration_minutes"
            case isRemote = "is_remote"
            case meetingLink = "meeting_link"
            case createdAt = "created_at"
        }
    }
    
    struct ProviderInfo: Codable {
        let id: String
        let name: String
        let specialties: [String]
        let profileImage: String?
        
        enum CodingKeys: String, CodingKey {
            case id, name, specialties
            case profileImage = "profile_image"
        }
    }
    
    struct UserInfo: Codable {
        let id: String
        let name: String
        let email: String
        let phone: String?
    }
}

// MARK: - Generic API Response Types
struct CreateAppointmentResponse: Codable {
    let message: String
    let appointmentId: String
    
    enum CodingKeys: String, CodingKey {
        case message
        case appointmentId = "appointment_id"
    }
}

struct CancelAppointmentResponse: Codable {
    let message: String
}
