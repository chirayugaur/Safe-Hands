import Testing
import Foundation
@testable import Kindred

@Suite("Decoding DTOs")
struct DecodingTests {
    
    @Test("Decode LoginResponse")
    func decodeLoginResponse() throws {
        let json = """
        {
            "token":"abc123",
            "access_token":"abc123",
            "refresh_token":"xyz789",
            "token_type":"Bearer",
            "user":{
                "id":"1",
                "name":"Alex",
                "email":"alex@example.com",
                "phone":"+1234567890",
                "child_name":"Sam",
                "child_age":7,
                "child_diagnosis":"ADHD",
                "user_type":"parent"
            }
        }
        """
        let data = Data(json.utf8)
        let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
        
        #expect(decoded.user.childAge == 7)
        #expect(decoded.user.name == "Alex")
        #expect(decoded.user.childName == "Sam")
    }
    
    @Test("Decode VerifyOTPResponse")
    func decodeVerifyOTPResponse() throws {
        let json = """
        {
            "verified": true,
            "message": "OTP verified successfully"
        }
        """
        let data = Data(json.utf8)
        let decoded = try JSONDecoder().decode(VerifyOTPResponse.self, from: data)
        
        #expect(decoded.verified == true)
        #expect(decoded.message == "OTP verified successfully")
    }
    
    @Test("Decode SendOTPResponse")
    func decodeSendOTPResponse() throws {
        let json = """
        {
            "message": "OTP sent successfully",
            "expires_in": 300
        }
        """
        let data = Data(json.utf8)
        let decoded = try JSONDecoder().decode(SendOTPResponse.self, from: data)
        
        #expect(decoded.message == "OTP sent successfully")
        #expect(decoded.expiresIn == 300)
    }
    
    @Test("Encode LoginRequest")
    func encodeLoginRequest() throws {
        let request = LoginRequest(email: "test@example.com", password: "password123")
        let data = try JSONEncoder().encode(request)
        let json = String(data: data, encoding: .utf8)
        
        #expect(json?.contains("test@example.com") == true)
        #expect(json?.contains("password123") == true)
    }
    
    @Test("Encode RegisterRequest")
    func encodeRegisterRequest() throws {
        let request = RegisterRequest(
            email: "test@example.com",
            password: "Password123!",
            name: "Test User",
            userType: "parent",
            childName: "Child Name",
            childAge: 5,
            childDiagnosis: "Autism",
            phone: "+1234567890"
        )
        let data = try JSONEncoder().encode(request)
        let json = String(data: data, encoding: .utf8)
        
        #expect(json?.contains("Test User") == true)
        #expect(json?.contains("parent") == true)
    }
}
