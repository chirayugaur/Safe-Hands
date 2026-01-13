import Foundation
import Combine

/// Offline-first network shim that feeds the UI with deterministic data.
/// All former backend calls now proxy to `MockDataService` or local stubs so the
/// app can run without any server available.
final class NetworkService: ObservableObject {
    static let shared = NetworkService()

    @Published var currentBaseURL: String = "demo://kindred"
    @Published var connectionStatus: ConnectionStatus = .connected
    @Published var currentVerificationToken: String?

    private let mockService = MockDataService.shared
    private let keychain = KeychainService.shared

    private init() {}

    // MARK: - Token Refresh (no-op in demo)

    func refreshAccessToken() -> AnyPublisher<Void, Error> {
        Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    // MARK: - OTP Flow

    func sendOTP(email: String, purpose: String = "verification") -> AnyPublisher<SendOTPResponse, Error> {
        let token = UUID().uuidString
        currentVerificationToken = token

        let response = SendOTPResponse(
            message: "A demo OTP has been generated.",
            expiresIn: 300,
            verificationToken: token
        )

        return Just(response)
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(250), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    func verifyOTP(email: String, otp: String) -> AnyPublisher<VerifyOTPResponse, Error> {
        guard let token = currentVerificationToken else {
            return Fail(error: NetworkError.serverError("No pending OTP request."))
                .eraseToAnyPublisher()
        }

        currentVerificationToken = nil

        let response = VerifyOTPResponse(
            verified: true,
            message: "OTP verified locally.",
            user: demoUserResponse(),
            accessToken: demoTokens().access,
            refreshToken: demoTokens().refresh
        )

        return Just(response)
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(200), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    func registerWithOTP(name: String, email: String, password: String, userType: UserType, childName: String? = nil, childAge: Int? = nil, childDiagnosis: String? = nil) -> AnyPublisher<LoginResponse, Error> {
        Just(demoLoginResponse())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func sendOTPAsync(email: String, purpose: String = "verification") async throws -> SendOTPResponse {
        try await withCheckedThrowingContinuation { continuation in
            _ = sendOTP(email: email, purpose: purpose)
                .sink(
                    receiveCompletion: { completion in
                        if case .failure(let error) = completion {
                            continuation.resume(throwing: error)
                        }
                    },
                    receiveValue: { continuation.resume(returning: $0) }
                )
        }
    }

    func verifyOTPAsync(email: String, otp: String) async throws -> VerifyOTPResponse {
        try await withCheckedThrowingContinuation { continuation in
            _ = verifyOTP(email: email, otp: otp)
                .sink(
                    receiveCompletion: { completion in
                        if case .failure(let error) = completion {
                            continuation.resume(throwing: error)
                        }
                    },
                    receiveValue: { continuation.resume(returning: $0) }
                )
        }
    }

    func registerWithOTPAsync(name: String, email: String, password: String, userType: UserType, childName: String? = nil, childAge: Int? = nil, childDiagnosis: String? = nil) async throws -> LoginResponse {
        demoLoginResponse()
    }

    // MARK: - Legacy Authentication (stubbed)

    func login(email: String, password: String) -> AnyPublisher<LoginResponse, Error> {
        Just(demoLoginResponse())
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(200), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    func register(name: String, email: String, password: String, userType: UserType, childName: String? = nil, childAge: Int? = nil, childDiagnosis: String? = nil) -> AnyPublisher<LoginResponse, Error> {
        Just(demoLoginResponse())
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(200), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    // MARK: - Token Validation

    func validateAccessToken() -> AnyPublisher<UserResponse, Error> {
        Just(demoUserResponse())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    // MARK: - Token Storage

    func storeTokens(accessToken: String, refreshToken: String) {
        keychain.store(key: "access_token", value: accessToken)
        keychain.store(key: "refresh_token", value: refreshToken)
    }

    func getAccessToken() -> String? {
        keychain.retrieve(key: "access_token")
    }

    func clearTokens() {
        keychain.delete(key: "access_token")
        keychain.delete(key: "refresh_token")
    }

    // MARK: - Resource APIs (mock backed)

    func fetchResources(category: String? = nil, featured: Bool = false) -> AnyPublisher<[ResourceResponse], Error> {
        var results = mockService.getResources(featuredOnly: featured)

        if let category = category {
            results = results.filter { $0.category.localizedCaseInsensitiveCompare(category) == .orderedSame }
        }

        return Just(results)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func fetchResourceDetails(resourceId: String) -> AnyPublisher<ResourceResponse, Error> {
        guard let resource = mockService.getResourceDetails(for: resourceId) else {
            return Fail(error: NetworkError.noData).eraseToAnyPublisher()
        }

        return Just(resource)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    // MARK: - Providers

    func fetchProviders(specialty: String? = nil, minRating: Double? = nil, city: String? = nil) -> AnyPublisher<[ProviderResponse], Error> {
        var providers = mockService.getProviders()

        if let specialty = specialty {
            providers = providers.filter { response in
                response.provider.specialties.contains { $0.localizedCaseInsensitiveCompare(specialty) == .orderedSame }
            }
        }

        if let minRating = minRating {
            providers = providers.filter { $0.provider.rating >= minRating }
        }

        if let city = city {
            providers = providers.filter { ($0.provider.city ?? "").localizedCaseInsensitiveContains(city) }
        }

        return Just(providers)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func fetchProviderDetails(providerId: String) -> AnyPublisher<ProviderDetailResponse, Error> {
        guard let details = mockService.getProviderDetails(for: providerId) else {
            return Fail(error: NetworkError.noData).eraseToAnyPublisher()
        }

        return Just(details)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    // MARK: - Appointments

    func fetchAppointments() -> AnyPublisher<[AppointmentResponse], Error> {
        Just(mockService.getAppointments())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func createAppointment(
        providerId: String,
        serviceType: String,
        appointmentDate: Date,
        durationMinutes: Int,
        isRemote: Bool,
        notes: String?
    ) -> AnyPublisher<CreateAppointmentResponse, Error> {
        let response = mockService.createAppointment(
            providerId: providerId,
            serviceType: serviceType,
            appointmentDate: appointmentDate,
            durationMinutes: durationMinutes,
            isRemote: isRemote,
            notes: notes
        )

        return Just(response)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func cancelAppointment(appointmentId: String) -> AnyPublisher<CancelAppointmentResponse, Error> {
        let response = mockService.cancelAppointment(id: appointmentId)

        return Just(response)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    // MARK: - OAuth Authentication

    func signInWithApple(identityToken: String, userIdentifier: String) -> AnyPublisher<LoginResponse, Error> {
        Just(demoLoginResponse())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func signInWithGoogle(idToken: String) -> AnyPublisher<LoginResponse, Error> {
        Just(demoLoginResponse())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    // MARK: - Demo Helpers

    private func demoUserResponse() -> UserResponse {
        UserResponse(
            id: "demo-user",
            name: "Alex Rivera",
            email: "alex@kindred.app",
            phone: "+1 (415) 555-0113",
            profileImage: nil,
            childName: "Liam",
            childAge: 9,
            childDiagnosis: "Autism Spectrum",
            userType: "parent"
        )
    }

    private func demoTokens() -> (access: String, refresh: String) {
        (
            access: "demo-access-token-\(UUID().uuidString.prefix(6))",
            refresh: "demo-refresh-token-\(UUID().uuidString.prefix(6))"
        )
    }

    private func demoLoginResponse() -> LoginResponse {
        let tokens = demoTokens()
        let response = LoginResponse(
            accessToken: tokens.access,
            refreshToken: tokens.refresh,
            tokenType: "bearer",
            user: demoUserResponse()
        )
        storeTokens(accessToken: tokens.access, refreshToken: tokens.refresh)
        return response
    }
}

// MARK: - Connection Status

enum ConnectionStatus {
    case unknown
    case connected
    case disconnected
    case testing
}

// MARK: - Network Errors

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data available"
        case .decodingError:
            return "Failed to decode response"
        case .serverError(let message):
            return message
        }
    }
}

// MARK: - Keychain Service for Token Storage

class KeychainService {
    static let shared = KeychainService()

    private init() {}

    func store(key: String, value: String) {
        let data = Data(value.utf8)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]

        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    func retrieve(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        guard status == errSecSuccess,
              let data = item as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }

        return value
    }

    func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]

        SecItemDelete(query as CFDictionary)
    }
}


