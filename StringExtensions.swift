import Foundation

extension String {
    var isValidEmail: Bool {
        Validation.isValidEmail(self)
    }
}
