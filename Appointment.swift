import Foundation
import SwiftData

@Model
final class Appointment {
    // Using simple property types compatible with SwiftData
    var id: String
    var parentId: String
    var providerId: String
    var serviceId: String
    var date: Date
    var duration: Int // in minutes
    var status: AppointmentStatus
    var notes: String?
    var isRemote: Bool
    
    init(id: String = UUID().uuidString,
         parentId: String,
         providerId: String,
         serviceId: String,
         date: Date,
         duration: Int,
         status: AppointmentStatus = .scheduled,
         notes: String? = nil,
         isRemote: Bool = false) {
        self.id = id
        self.parentId = parentId
        self.providerId = providerId
        self.serviceId = serviceId
        self.date = date
        self.duration = duration
        self.status = status
        self.notes = notes
        self.isRemote = isRemote
    }
}

enum AppointmentStatus: String, Codable, CaseIterable {
    case scheduled
    case confirmed
    case completed
    case cancelled
}