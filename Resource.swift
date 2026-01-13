import Foundation
import SwiftData

@Model
class Resource {
    var id: String
    var title: String
    var resourceDescription: String
    var contentType: ResourceType
    var contentURL: String
    var thumbnailURL: String?
    var tags: [String]
    var createdAt: Date
    var isFeatured: Bool
    
    init(id: String = UUID().uuidString,
         title: String,
         resourceDescription: String,
         contentType: ResourceType,
         contentURL: String,
         thumbnailURL: String? = nil,
         tags: [String],
         isFeatured: Bool = false) {
        self.id = id
        self.title = title
        self.resourceDescription = resourceDescription
        self.contentType = contentType
        self.contentURL = contentURL
        self.thumbnailURL = thumbnailURL
        self.tags = tags
        self.createdAt = Date()
        self.isFeatured = isFeatured
    }
}

enum ResourceType: String, Codable {
    case article
    case video
    case audio
    case pdf
    case link
}