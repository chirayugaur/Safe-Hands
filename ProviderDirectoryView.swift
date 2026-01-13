import SwiftUI

struct ProviderDirectoryView: View {
    // TODO: Switch back to live data after demo
    // @StateObject private var viewModel = ProviderViewModel()
    
    private let mockStore = MockStore.shared
    @State private var searchText = ""
    @State private var selectedSpecialty: String?
    @State private var showFilters = false
    @State private var isRemoteOnly = false
    @State private var maxDistance = 25.0
    
    // Get unique specialties from mock providers
    private var specialties: [String] {
        Array(Set(mockStore.providers.map { $0.specialty })).sorted()
    }
    
    // Filter providers based on search and specialty
    private var filteredProviders: [MockProvider] {
        var providers = mockStore.providers
        
        if !searchText.isEmpty {
            providers = providers.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.specialty.localizedCaseInsensitiveContains(searchText) ||
                $0.location.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if let specialty = selectedSpecialty {
            providers = providers.filter { $0.specialty == specialty }
        }
        
        return providers
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Search providers", text: $searchText)
                        .autocapitalization(.none)
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, Theme.spacing)
                
                // Specialty filters
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(specialties, id: \.self) { specialty in
                            SpecialtyFilterButton(
                                specialty: specialty,
                                isSelected: selectedSpecialty == specialty
                            ) {
                                if selectedSpecialty == specialty {
                                    selectedSpecialty = nil
                                } else {
                                    selectedSpecialty = specialty
                                }
                            }
                        }
                    }
                    .padding(.horizontal, Theme.spacing)
                }
            }
            .padding(.vertical, 12)
            .background(Theme.background)
            .shadow(color: Theme.shadow, radius: 5, x: 0, y: 2)
                
                // Filter options (disabled for demo)
                if showFilters {
                    VStack(alignment: .leading, spacing: 15) {
                        Toggle("Remote sessions only", isOn: $isRemoteOnly)
                        
                        VStack(alignment: .leading) {
                            Text("Maximum distance: \(Int(maxDistance)) km")
                                .font(Theme.body())
                            
                            Slider(value: $maxDistance, in: 5...100, step: 5)
                        }
                        
                        Button(action: {
                            withAnimation {
                                showFilters = false
                            }
                        }) {
                            Text("Apply Filters")
                                .font(Theme.headline())
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Theme.accent)
                                .cornerRadius(Theme.buttonCorner)
                        }
                    }
                    .padding(Theme.spacing)
                    .background(Theme.cardBackground)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                // Provider list
                ScrollView {
                    if filteredProviders.isEmpty {
                        VStack(spacing: 15) {
                            Image(systemName: "person.2.slash")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("No providers found")
                                .font(Theme.headline())
                            Text("Try adjusting your search or filters")
                                .font(Theme.body())
                                .foregroundColor(Theme.muted)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        LazyVStack(spacing: Theme.spacing) {
                            ForEach(filteredProviders) { provider in
                                NavigationLink(destination: ProviderDetailView(provider: provider)) {
                                    ProviderCard(provider: provider)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(Theme.spacing)
                    }
                }
                // TODO: Re-enable after demo
                // .refreshable {
                //     viewModel.refreshProviders()
                // }
            }
            .navigationTitle("Find Providers")
            // TODO: Re-enable after demo
            // .onAppear {
            //     if viewModel.providers.isEmpty {
            //         viewModel.fetchProviders()
            //     }
            // }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        withAnimation {
                            showFilters.toggle()
                        }
                    }) {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(.primary)
                    }
                }
            }
    }
}

// MARK: - Specialty Filter Button
struct SpecialtyFilterButton: View {
    let specialty: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(specialty)
                .font(Theme.caption())
                .fontWeight(.medium)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Theme.accent : Color(.systemGray6))
                .foregroundColor(isSelected ? .white : Theme.textPrimary)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.pillCorner)
                        .stroke(isSelected ? Color.clear : Color.gray.opacity(0.2), lineWidth: 1)
                )
                .cornerRadius(Theme.pillCorner)
        }
    }
}

// MARK: - Previews
#Preview("Provider Directory") {
    NavigationStack {
        ProviderDirectoryView()
    }
}

#Preview("Dark Mode") {
    NavigationStack {
        ProviderDirectoryView()
    }
    .preferredColorScheme(.dark)
}