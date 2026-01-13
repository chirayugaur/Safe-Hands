import Foundation
import Combine

final class ProviderViewModel: ObservableObject {
    @Published var providers: [ProviderResponse] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedSpecialty: String?
    @Published var selectedCity: String?

    private let mockService = MockDataService.shared
    private var cancellables = Set<AnyCancellable>()

    var filteredProviders: [ProviderResponse] {
        guard !searchText.isEmpty else { return providers }
        return providers.filter { provider in
            provider.user.name.localizedCaseInsensitiveContains(searchText) ||
            provider.provider.specialties.contains { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }

    func fetchProviders(specialty: String? = nil, minRating: Double? = nil, city: String? = nil) {
        isLoading = true
        errorMessage = nil

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            guard let self = self else { return }
            var data = self.mockService.getProviders()

            if let specialty = specialty {
                data = data.filter { response in
                    response.provider.specialties.contains { $0.localizedCaseInsensitiveCompare(specialty) == .orderedSame }
                }
            }

            if let minRating = minRating {
                data = data.filter { $0.provider.rating >= minRating }
            }

            if let city = city {
                data = data.filter { ($0.provider.city ?? "").localizedCaseInsensitiveContains(city) }
            }

            self.providers = data
            self.isLoading = false
        }
    }

    func fetchProviderDetails(providerId: String, completion: @escaping (Result<ProviderDetailResponse, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            guard let self = self else { return }
            if let details = self.mockService.getProviderDetails(for: providerId) {
                completion(.success(details))
            } else {
                completion(.failure(NSError(domain: "MockData", code: 0, userInfo: [NSLocalizedDescriptionKey: "Provider not found"])) )
            }
        }
    }

    func refreshProviders() {
        fetchProviders(specialty: selectedSpecialty, city: selectedCity)
    }
}

