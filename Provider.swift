import Foundation
import SwiftData

@Model
class Provider {
    var id: String
    var userId: String
    var specialties: [String]
    var qualifications: [String]
    var experience: Int // in years
    var services: [Service]?
    var availability: [Availability]?
    var rating: Double
    var reviewCount: Int
    var bio: String
    var isVerified: Bool
    
    init(id: String = UUID().uuidString,
         userId: String,
         specialties: [String],
         qualifications: [String],
         experience: Int,
         services: [Service]? = nil,
         availability: [Availability]? = nil,
         rating: Double = 0.0,
         reviewCount: Int = 0,
         bio: String,
         isVerified: Bool = false) {
        self.id = id
        self.userId = userId
        self.specialties = specialties
        self.qualifications = qualifications
        self.experience = experience
        self.services = services
        self.availability = availability
        self.rating = rating
        self.reviewCount = reviewCount
        self.bio = bio
        self.isVerified = isVerified
    }
}

struct Availability: Codable, Hashable {
    var dayOfWeek: Int // 1 = Sunday, 7 = Saturday
    var startTime: Date
    var endTime: Date
}