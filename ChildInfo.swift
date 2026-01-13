import Foundation

/// A value type representing child information.
/// Keep this as a struct unless you need reference semantics or SwiftData persistence.
struct ChildInfo: Codable, Equatable {
    var name: String
    var age: Int
    var diagnosis: String
    var additionalNotes: String?
    
    // Plain initializer (no 'convenience' allowed on structs)
    init(name: String, age: Int, diagnosis: String, additionalNotes: String? = nil) {
        self.name = name
        self.age = age
        self.diagnosis = diagnosis
        self.additionalNotes = additionalNotes
    }
}

// Example of safe usage / unwrapping
/*
 Usage example:
 
 // Safe unwrapping with guard
 guard let child = childInfo else {
     // handle absence (return, show placeholder, or log)
     return
 }
 let name = child.name
 
 // Or, if a default makes sense:
 let child = childInfo ?? ChildInfo(name: "Unknown", age: 0, diagnosis: "None")
 */