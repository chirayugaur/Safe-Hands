import Foundation
import Combine

final class ResourceViewModel: ObservableObject {
    @Published var resources: [ResourceResponse] = []
    @Published var featuredResources: [ResourceResponse] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedCategory: String?

    private let mockService = MockDataService.shared

    var filteredResources: [ResourceResponse] {
        guard !searchText.isEmpty else { return resources }
        return resources.filter { resource in
            resource.title.localizedCaseInsensitiveContains(searchText) ||
            resource.description.localizedCaseInsensitiveContains(searchText) ||
            (resource.tags?.contains { $0.localizedCaseInsensitiveContains(searchText) } ?? false)
        }
    }

    func fetchResources(category: String? = nil, featured: Bool = false) {
        isLoading = true
        errorMessage = nil

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            guard let self = self else { return }
            var data = self.mockService.getResources(featuredOnly: featured)

            if let category = category {
                data = data.filter { $0.category.localizedCaseInsensitiveCompare(category) == .orderedSame }
            }

            if featured {
                self.featuredResources = data
            } else {
                self.resources = data
            }

            self.isLoading = false
        }
    }

    func fetchResourceDetails(resourceId: String, completion: @escaping (Result<ResourceResponse, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            guard let self = self else { return }
            if let resource = self.mockService.getResourceDetails(for: resourceId) {
                completion(.success(resource))
            } else {
                completion(.failure(NSError(domain: "MockData", code: 0, userInfo: [NSLocalizedDescriptionKey: "Resource not found"])) )
            }
        }
    }

    func refreshResources() {
        fetchResources(category: selectedCategory)
    }

    func loadFeaturedResources() {
        fetchResources(featured: true)
    }
}

