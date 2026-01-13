import XCTest
import Combine
@testable import Kindred

// MARK: - Comprehensive Error Handling Tests

class ErrorHandlingTests: XCTestCase {
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        cancellables = Set<AnyCancellable>()
        
        // Register error types for testing
        APIError.registerType()
        NetworkError.registerType()
    }
    
    override func tearDown() {
        cancellables = nil
        ErrorMonitor.resetStats()
        super.tearDown()
    }
    
    // MARK: - APIError Tests
    
    func testAPIErrorParsing() {
        // Test email not found error
        let emailNotFoundError = APIError.from(statusCode: 400, message: "Email not found")
        XCTAssertEqual(emailNotFoundError, .emailNotFound)
        
        // Test rate limiting error
        let rateLimitError = APIError.from(statusCode: 429, message: "Rate limit exceeded: 3 per 1 minute")
        if case .rateLimited(let seconds) = rateLimitError {
            XCTAssertTrue(seconds > 0)
        } else {
            XCTFail("Expected rate limited error")
        }
        
        // Test validation error
        let validationError = APIError.from(statusCode: 422, message: "Invalid email format")
        if case .validationError(let message) = validationError {
            XCTAssertTrue(message.contains("email"))
        } else {
            XCTFail("Expected validation error")
        }
    }
    
    func testAPIErrorLocalizedDescription() {
        let emailNotFound = APIError.emailNotFound
        XCTAssertEqual(emailNotFound.localizedDescription, "No account found with this email")
        
        let rateLimited = APIError.rateLimited(seconds: 30)
        XCTAssertTrue(rateLimited.localizedDescription.contains("30 seconds"))
        
        let networkError = APIError.networkError
        XCTAssertEqual(networkError.localizedDescription, "Network connection issue. Please check your internet connection")
    }
    
    func testAPIErrorSuggestedActions() {
        let emailNotFound = APIError.emailNotFound
        XCTAssertEqual(emailNotFound.suggestedAction, "Would you like to create an account?")
        
        let rateLimited = APIError.rateLimited(seconds: 30)
        XCTAssertEqual(rateLimited.suggestedAction, "Wait before trying again")
        
        let networkError = APIError.networkError
        XCTAssertEqual(networkError.suggestedAction, "Check your internet connection and try again")
    }
    
    // MARK: - Type Safety Tests
    
    func testTypeSafeErrorConversion() {
        let apiError = APIError.emailNotFound
        let genericError = apiError.asGenericError()
        
        XCTAssertTrue(genericError is Error)
        XCTAssertTrue(genericError is APIError)
    }
    
    func testPublisherTypeSafety() {
        let publisher = Just("test")
            .setFailureType(to: Error.self)
            .typeSafeRateLimited(for: "test-endpoint")
        
        // This should compile without type errors
        XCTAssertNotNil(publisher)
    }
    
    // MARK: - Rate Limiting Tests
    
    func testRateLimiter() {
        let rateLimiter = RateLimiter.shared
        
        // Reset for clean test
        rateLimiter.reset(for: "test-endpoint")
        
        // First request should be allowed
        XCTAssertTrue(rateLimiter.canMakeRequest(for: "test-endpoint"))
        
        // Record 3 requests (the limit)
        for _ in 0..<3 {
            rateLimiter.recordRequest(for: "test-endpoint")
        }
        
        // Fourth request should be rate limited
        XCTAssertFalse(rateLimiter.canMakeRequest(for: "test-endpoint"))
        
        // Check remaining requests
        XCTAssertEqual(rateLimiter.remainingRequests(for: "test-endpoint"), 0)
    }
    
    func testRateLimiterTimeCalculation() {
        let rateLimiter = RateLimiter.shared
        rateLimiter.reset(for: "test-endpoint")
        
        // Record requests to trigger rate limiting
        for _ in 0..<3 {
            rateLimiter.recordRequest(for: "test-endpoint")
        }
        
        let timeUntilNext = rateLimiter.timeUntilNextRequest(for: "test-endpoint")
        XCTAssertNotNil(timeUntilNext)
        XCTAssertTrue(timeUntilNext! > 0)
    }
    
    // MARK: - Error Monitoring Tests
    
    func testErrorMonitoring() {
        let apiError = APIError.emailNotFound
        ErrorMonitor.recordError(apiError, context: "test")
        
        let stats = ErrorMonitor.getErrorStats()
        XCTAssertTrue(stats.count > 0)
        
        // Check if our error was recorded
        let errorKey = "APIError:test"
        XCTAssertTrue(stats.keys.contains(errorKey))
        XCTAssertEqual(stats[errorKey], 1)
    }
    
    func testErrorRecoverySystem() {
        let rateLimitError = APIError.rateLimited(seconds: 30)
        let canRecover = ErrorRecoverySystem.attemptRecovery(rateLimitError)
        XCTAssertTrue(canRecover)
        
        let emailNotFoundError = APIError.emailNotFound
        let cannotRecover = ErrorRecoverySystem.attemptRecovery(emailNotFoundError)
        XCTAssertFalse(cannotRecover)
    }
    
    // MARK: - Integration Tests
    
    func testNetworkServiceErrorHandling() {
        let expectation = XCTestExpectation(description: "Network service error handling")
        
        let networkService = NetworkService.shared
        
        // Test with invalid email to trigger error
        networkService.sendOTP(email: "invalid-email", purpose: "login")
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        // Should receive a validation error
                        XCTAssertTrue(error is APIError)
                        expectation.fulfill()
                    }
                },
                receiveValue: { _ in
                    XCTFail("Should not receive value for invalid email")
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    // MARK: - Error Type Registry Tests
    
    func testErrorTypeRegistry() {
        XCTAssertTrue(ErrorTypeRegistry.isRegistered(APIError.self))
        XCTAssertTrue(ErrorTypeRegistry.isRegistered(NetworkError.self))
        
        let registeredTypes = ErrorTypeRegistry.getAllRegisteredTypes()
        XCTAssertTrue(registeredTypes.contains("APIError"))
        XCTAssertTrue(registeredTypes.contains("NetworkError"))
    }
    
    // MARK: - Performance Tests
    
    func testErrorParsingPerformance() {
        measure {
            for _ in 0..<1000 {
                _ = APIError.from(statusCode: 400, message: "Email not found")
                _ = APIError.from(statusCode: 429, message: "Rate limit exceeded")
                _ = APIError.from(statusCode: 422, message: "Invalid email format")
            }
        }
    }
    
    func testRateLimiterPerformance() {
        let rateLimiter = RateLimiter.shared
        rateLimiter.reset(for: "performance-test")
        
        measure {
            for _ in 0..<1000 {
                _ = rateLimiter.canMakeRequest(for: "performance-test")
                rateLimiter.recordRequest(for: "performance-test")
            }
        }
    }
}

// MARK: - Mock Objects for Testing

class MockNetworkService: NetworkService {
    var shouldFail = false
    var mockError: APIError = .networkError
    
    override func sendOTP(email: String, purpose: String) -> AnyPublisher<SendOTPResponse, Error> {
        if shouldFail {
            return Fail(error: mockError).eraseToAnyPublisher()
        } else {
            let response = SendOTPResponse(
                message: "OTP sent successfully",
                email: email,
                expiresInMinutes: 10
            )
            return Just(response).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
    }
}

// MARK: - Test Extensions

extension ErrorHandlingTests {
    func testMockNetworkService() {
        let mockService = MockNetworkService()
        
        // Test success case
        mockService.shouldFail = false
        let expectation1 = XCTestExpectation(description: "Success case")
        
        mockService.sendOTP(email: "test@example.com", purpose: "login")
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { response in
                    XCTAssertEqual(response.email, "test@example.com")
                    expectation1.fulfill()
                }
            )
            .store(in: &cancellables)
        
        // Test failure case
        mockService.shouldFail = true
        mockService.mockError = .emailNotFound
        let expectation2 = XCTestExpectation(description: "Failure case")
        
        mockService.sendOTP(email: "test@example.com", purpose: "login")
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTAssertTrue(error is APIError)
                        expectation2.fulfill()
                    }
                },
                receiveValue: { _ in
                    XCTFail("Should not receive value in failure case")
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation1, expectation2], timeout: 5.0)
    }
}
