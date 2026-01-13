import Foundation
import SwiftData

@Model
class Service {
    var id: String
    var providerId: String
    var name: String
    var serviceDescription: String
    var price: Double
    var duration: Int // in minutes
    var isRemote: Bool
    
    init(id: String = UUID().uuidString,
         providerId: String,
         name: String,
         serviceDescription: String,
         price: Double,
         duration: Int,
         isRemote: Bool) {
        self.id = id
        self.providerId = providerId
        self.name = name
        self.serviceDescription = serviceDescription
        self.price = price
        self.duration = duration
        self.isRemote = isRemote
    }
}
