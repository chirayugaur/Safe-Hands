import Foundation

/// Centralized validation utilities
enum Validation {
    // MARK: - Email Validation
    
    /// Validates email format
    /// - Parameter email: Email string to validate
    /// - Returns: True if email format is valid
    static func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    // MARK: - Password Validation
    
    /// Validates password strength
    /// - Parameter password: Password to validate
    /// - Returns: True if password meets minimum requirements
    static func isValidPassword(_ password: String) -> Bool {
        // At least 8 characters
        guard password.count >= 8 else { return false }
        
        // Contains at least one number
        let numberRegex = ".*[0-9]+.*"
        let hasNumber = NSPredicate(format: "SELF MATCHES %@", numberRegex).evaluate(with: password)
        
        // Contains at least one special character
        let specialCharRegex = ".*[!@#$%^&*(),.?\":{}|<>]+.*"
        let hasSpecialChar = NSPredicate(format: "SELF MATCHES %@", specialCharRegex).evaluate(with: password)
        
        return hasNumber && hasSpecialChar
    }
    
    /// Get password validation error message
    /// - Parameter password: Password to validate
    /// - Returns: Error message if invalid, nil if valid
    static func passwordValidationMessage(_ password: String) -> String? {
        if password.isEmpty {
            return "Password is required"
        }
        
        if password.count < 8 {
            return "Password must be at least 8 characters"
        }
        
        let numberRegex = ".*[0-9]+.*"
        let hasNumber = NSPredicate(format: "SELF MATCHES %@", numberRegex).evaluate(with: password)
        
        if !hasNumber {
            return "Password must contain at least one number"
        }
        
        let specialCharRegex = ".*[!@#$%^&*(),.?\":{}|<>]+.*"
        let hasSpecialChar = NSPredicate(format: "SELF MATCHES %@", specialCharRegex).evaluate(with: password)
        
        if !hasSpecialChar {
            return "Password must contain at least one special character"
        }
        
        return nil
    }
    
    // MARK: - OTP Validation
    
    /// Validates OTP format (6 digits)
    /// - Parameter otp: OTP string to validate
    /// - Returns: True if OTP format is valid
    static func isValidOTP(_ otp: String) -> Bool {
        let otpRegex = "^[0-9]{6}$"
        let otpPredicate = NSPredicate(format: "SELF MATCHES %@", otpRegex)
        return otpPredicate.evaluate(with: otp)
    }
    
    // MARK: - Name Validation
    
    /// Validates name (not empty, reasonable length)
    /// - Parameter name: Name to validate
    /// - Returns: True if name is valid
    static func isValidName(_ name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.count >= 2 && trimmed.count <= 100
    }
}
