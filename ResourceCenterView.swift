import SwiftUI

struct ResourceCenterView: View {
    @StateObject private var viewModel = ResourceViewModel()
    
    // Sample categories - would come from backend in real app
    let categories = ["educational", "therapy_guides", "development", "behavior", "communication", "activities"]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBarView
                categoryFiltersView
                contentScrollView
            }
            .navigationTitle("Resources")
            .onAppear {
                if viewModel.resources.isEmpty {
                    viewModel.fetchResources()
                    viewModel.loadFeaturedResources()
                }
            }
            .refreshable {
                viewModel.refreshResources()
                viewModel.loadFeaturedResources()
            }
        }
    }
    
    // MARK: - Search Bar
    
    private var searchBarView: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search resources", text: $viewModel.searchText)
                .autocapitalization(.none)
            
            if !viewModel.searchText.isEmpty {
                Button(action: {
                    viewModel.searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(10)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .padding(.horizontal)
    }
    
    // MARK: - Category Filters
    
    private var categoryFiltersView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(categories, id: \.self) { category in
                    CategoryButton(category: category, viewModel: viewModel)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }
    
    // MARK: - Content Scroll View
    
    private var contentScrollView: some View {
        ScrollView {
            if viewModel.isLoading {
                loadingView
            } else if let error = viewModel.errorMessage {
                errorView(message: error)
            } else {
                resourceContentView
            }
        }
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        ProgressView("Loading resources...")
            .padding()
    }
    
    // MARK: - Error View
    
    private func errorView(message: String) -> some View {
        VStack(spacing: 15) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            Text("Error loading resources")
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Button("Retry") {
                viewModel.refreshResources()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    // MARK: - Resource Content
    
    private var resourceContentView: some View {
        VStack(alignment: .leading, spacing: 20) {
            if !viewModel.featuredResources.isEmpty {
                featuredResourcesSection
            }
            latestResourcesSection
            supportGroupsSection
        }
        .padding(.vertical)
    }
    
    // MARK: - Featured Resources Section
    
    private var featuredResourcesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Featured Resources")
                .font(.headline)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(viewModel.featuredResources) { resource in
                        NavigationLink(destination: ResourceDetailView(resourceId: resource.id)) {
                            FeaturedResourceCard(
                                title: resource.title,
                                description: resource.description,
                                type: ResourceType(rawValue: resource.category) ?? .article,
                                imageURL: resource.imageUrl
                            )
                            .frame(width: 280, height: 200)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    // MARK: - Latest Resources Section
    
    private var latestResourcesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(viewModel.filteredResources.isEmpty ? "No Resources Found" : "Resources")
                .font(.headline)
                .padding(.horizontal)
            
            if viewModel.filteredResources.isEmpty {
                Text("No resources available")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
            } else {
                ForEach(viewModel.filteredResources) { resource in
                    NavigationLink(destination: ResourceDetailView(resourceId: resource.id)) {
                        ResourceListItem(
                            title: resource.title,
                            description: resource.description,
                            type: ResourceType(rawValue: resource.category) ?? .article,
                            date: Date()
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                }
            }
        }
    }
    
    // MARK: - Support Groups Section
    
    private var supportGroupsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Local Support Groups")
                .font(.headline)
                .padding(.horizontal)
            
            ForEach(0..<3) { _ in
                SupportGroupCard(
                    name: "Mumbai Autism Parents Network",
                    location: "Mumbai, Maharashtra",
                    memberCount: Int.random(in: 50...500),
                    nextMeeting: Date().addingTimeInterval(Double.random(in: 1...14) * 86400)
                )
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Category Button Component

struct CategoryButton: View {
    let category: String
    @ObservedObject var viewModel: ResourceViewModel
    
    var body: some View {
        Button(action: {
            if viewModel.selectedCategory == category {
                viewModel.selectedCategory = nil
            } else {
                viewModel.selectedCategory = category
            }
            viewModel.refreshResources()
        }) {
            Text(category.replacingOccurrences(of: "_", with: " ").capitalized)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(viewModel.selectedCategory == category ? Color.blue : Color(.systemGray6))
                .foregroundColor(viewModel.selectedCategory == category ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

// MARK: - Featured Resource Card

struct FeaturedResourceCard: View {
    var title: String
    var description: String
    var type: ResourceType
    var imageURL: String?
    
    var body: some View {
        VStack(alignment: .leading) {
            ZStack(alignment: .topTrailing) {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 120)
                    .overlay(
                        Group {
                            if type == .video {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white)
                            } else if type == .article {
                                Image(systemName: "doc.text.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "book.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white)
                            }
                        }
                    )
                
                Text(type.rawValue.capitalized)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(typeColor(for: type))
                    .foregroundColor(.white)
                    .cornerRadius(5)
                    .padding(8)
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .lineLimit(2)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
        }
        .background(.ultraThinMaterial)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    func typeColor(for type: ResourceType) -> Color {
        switch type {
        case .article:
            return .blue
        case .video:
            return .red
        case .audio:
            return .purple
        case .pdf:
            return .orange
        case .link:
            return .green
        }
    }
}

struct ResourceListItem: View {
    var title: String
    var description: String
    var type: ResourceType
    var date: Date
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(typeColor(for: type))
                    .frame(width: 50, height: 50)
                
                Image(systemName: typeIcon(for: type))
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack {
                    Text(date, style: .date)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(type.rawValue.capitalized)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(typeColor(for: type).opacity(0.2))
                        .foregroundColor(typeColor(for: type))
                        .cornerRadius(5)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    func typeColor(for type: ResourceType) -> Color {
        switch type {
        case .article:
            return .blue
        case .video:
            return .red
        case .audio:
            return .purple
        case .pdf:
            return .orange
        case .link:
            return .green
        }
    }
    
    func typeIcon(for type: ResourceType) -> String {
        switch type {
        case .article:
            return "doc.text.fill"
        case .video:
            return "play.rectangle.fill"
        case .audio:
            return "headphones"
        case .pdf:
            return "doc.fill"
        case .link:
            return "link"
        }
    }
}

struct SupportGroupCard: View {
    var name: String
    var location: String
    var memberCount: Int
    var nextMeeting: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(name)
                .font(.headline)
            
            HStack {
                Image(systemName: "mappin.circle.fill")
                    .foregroundColor(.red)
                    .font(.caption)
                
                Text(location)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Image(systemName: "person.3.fill")
                    .foregroundColor(.blue)
                    .font(.caption)
                
                Text("\(memberCount) members")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.orange)
                    .font(.caption)
                
                Text("Next meeting: \(nextMeeting, style: .date)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Button(action: {}) {
                Text("Join Group")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    ResourceCenterView()
}
