//
//  EnhancedResourcesView.swift
//  Kindred
//
//  Engaging resources view with personalized recommendations
//

import SwiftUI

struct EnhancedResourcesView: View {
    private let mockStore = MockStore.shared
    @State private var searchText = ""
    @State private var selectedCategory: String?
    
    var filteredResources: [MockResource] {
        if searchText.isEmpty {
            return mockStore.resources
        }
        return mockStore.resources.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.category.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                // Hero Section
                HeroSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Search Bar
                SearchBar(text: $searchText)
                    .padding(.horizontal, Theme.spacing)
                
                // Quick Start Section
                QuickStartSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Recommended for You
                RecommendedSection()
                    .padding(.horizontal, Theme.spacing)
                
                // Categories
                CategoriesSection(selectedCategory: $selectedCategory)
                    .padding(.horizontal, Theme.spacing)
                
                // All Resources
                AllResourcesSection(resources: filteredResources)
                    .padding(.horizontal, Theme.spacing)
            }
            .padding(.vertical, Theme.spacing)
        }
        .navigationTitle("Learning Hub")
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Hero Section
struct HeroSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your Learning Journey")
                        .font(Theme.title(24))
                        .foregroundColor(Theme.textPrimary)
                    
                    Text("3 of 8 articles read this week")
                        .font(Theme.body())
                        .foregroundColor(Theme.muted)
                }
                
                Spacer()
                
                // Progress Ring
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 6)
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .trim(from: 0, to: 0.375)
                        .stroke(
                            LinearGradient(
                                colors: [.orange, .pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))
                    
                    Text("38%")
                        .font(Theme.caption())
                        .foregroundColor(Theme.textPrimary)
                }
            }
            
            // Streak Badge
            HStack(spacing: 8) {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                
                Text("5 day learning streak! 🔥")
                    .font(Theme.body())
                    .foregroundColor(Theme.textPrimary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(Theme.pillCorner)
        }
        .padding(Theme.spacingLarge)
        .background(
            LinearGradient(
                colors: [Color.orange.opacity(0.1), Color.pink.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(Theme.cardCorner)
    }
}

// MARK: - Search Bar
struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search articles, guides, tips...", text: $text)
                .font(Theme.body())
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Quick Start Section
struct QuickStartSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                
                Text("Start Here")
                    .font(Theme.headline(20))
                    .foregroundColor(Theme.textPrimary)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.spacing) {
                    QuickStartCard(
                        icon: "book.fill",
                        title: "New Parent Guide",
                        subtitle: "5 min read",
                        color: .blue
                    )
                    
                    QuickStartCard(
                        icon: "heart.fill",
                        title: "First Steps",
                        subtitle: "3 min read",
                        color: .pink
                    )
                    
                    QuickStartCard(
                        icon: "lightbulb.fill",
                        title: "Quick Tips",
                        subtitle: "2 min read",
                        color: .orange
                    )
                }
            }
        }
    }
}

struct QuickStartCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Theme.headline())
                    .foregroundColor(Theme.textPrimary)
                
                Text(subtitle)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
            }
        }
        .frame(width: 160)
        .padding(Theme.spacing)
        .background(color.opacity(0.1))
        .cornerRadius(Theme.cardCorner)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Recommended Section
struct RecommendedSection: View {
    private let mockStore = MockStore.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.purple)
                
                Text("Recommended for You")
                    .font(Theme.headline(20))
                    .foregroundColor(Theme.textPrimary)
                
                Spacer()
                
                Text("Based on Aarav's needs")
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
            }
            
            ForEach(mockStore.resources.prefix(2)) { resource in
                NavigationLink(destination: ResourceDetailView(resource: resource)) {
                    RecommendedResourceCard(resource: resource)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct RecommendedResourceCard: View {
    let resource: MockResource
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [resource.backgroundColor.opacity(0.6), resource.backgroundColor.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                
                Image(systemName: resource.iconName)
                    .font(.title2)
                    .foregroundColor(.white)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(resource.title)
                    .font(Theme.headline())
                    .foregroundColor(Theme.textPrimary)
                    .lineLimit(2)
                
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(Theme.caption())
                        Text(resource.readTime)
                            .font(Theme.caption())
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "person.circle")
                            .font(Theme.caption())
                        Text(resource.author)
                            .font(Theme.caption())
                    }
                }
                .foregroundColor(Theme.muted)
                
                Text(resource.category)
                    .font(Theme.caption())
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(resource.backgroundColor)
                    .cornerRadius(Theme.pillCorner)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(Theme.muted)
        }
        .padding(Theme.spacing)
        .cardStyle()
    }
}

// MARK: - Categories Section
struct CategoriesSection: View {
    @Binding var selectedCategory: String?
    
    let categories = [
        ("Education", "book.fill", Color.blue),
        ("Guide", "map.fill", Color.green),
        ("Activities", "figure.run", Color.orange),
        ("Health", "heart.fill", Color.red),
        ("Legal", "doc.text.fill", Color.purple)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("Browse by Category")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.spacing) {
                ForEach(categories, id: \.0) { category in
                    CategoryCard(
                        title: category.0,
                        icon: category.1,
                        color: category.2,
                        isSelected: selectedCategory == category.0,
                        action: {
                            selectedCategory = selectedCategory == category.0 ? nil : category.0
                        }
                    )
                }
            }
        }
    }
}

struct CategoryCard: View {
    let title: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : color)
                
                Text(title)
                    .font(Theme.body())
                    .foregroundColor(isSelected ? .white : Theme.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.spacingLarge)
            .background(isSelected ? color : color.opacity(0.1))
            .cornerRadius(Theme.cardCorner)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCorner)
                    .stroke(color.opacity(isSelected ? 0 : 0.3), lineWidth: 1)
            )
        }
    }
}

// MARK: - All Resources Section
struct AllResourcesSection: View {
    let resources: [MockResource]
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text("All Resources")
                .font(Theme.headline(20))
                .foregroundColor(Theme.textPrimary)
            
            ForEach(resources) { resource in
                NavigationLink(destination: ResourceDetailView(resource: resource)) {
                    CompactResourceCard(resource: resource)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct CompactResourceCard: View {
    let resource: MockResource
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            // Icon
            ZStack {
                Circle()
                    .fill(resource.backgroundColor.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: resource.iconName)
                    .foregroundColor(resource.backgroundColor)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(resource.title)
                    .font(Theme.body())
                    .foregroundColor(Theme.textPrimary)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    Text(resource.category)
                        .font(Theme.caption())
                        .foregroundColor(Theme.muted)
                    
                    Text("•")
                        .foregroundColor(Theme.muted)
                    
                    Text(resource.readTime)
                        .font(Theme.caption())
                        .foregroundColor(Theme.muted)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(Theme.caption())
                .foregroundColor(Theme.muted)
        }
        .padding(Theme.spacing)
        .background(Color(.systemGray6))
        .cornerRadius(Theme.buttonCorner)
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        EnhancedResourcesView()
    }
}

#Preview("Dark Mode") {
    NavigationStack {
        EnhancedResourcesView()
    }
    .preferredColorScheme(.dark)
}
