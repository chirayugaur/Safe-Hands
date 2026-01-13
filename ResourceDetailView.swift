//
//  ResourceDetailView.swift
//  Kindred
//
//  Detailed resource view with full content
//

import SwiftUI

struct ResourceDetailView: View {
    let resource: MockResource?
    let resourceId: String?
    @State private var isBookmarked = false
    
    // Convenience initializer for MockResource
    init(resource: MockResource) {
        self.resource = resource
        self.resourceId = nil
    }
    
    // Convenience initializer for resourceId (backward compatibility)
    init(resourceId: String) {
        self.resourceId = resourceId
        // Try to find the resource in mock data
        self.resource = MockStore.shared.resources.first { $0.id == resourceId }
    }
    
    private var displayResource: MockResource {
        resource ?? MockStore.shared.resources[0] // Fallback to first resource
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                // Header with icon
                ResourceHeaderSection(resource: displayResource)
                
                // Metadata
                ResourceMetadata(resource: displayResource)
                    .padding(.horizontal, Theme.spacing)
                
                // Content
                ResourceContent(content: displayResource.content)
                    .padding(.horizontal, Theme.spacing)
                
                // Action Buttons
                ResourceActions(isBookmarked: $isBookmarked)
                    .padding(.horizontal, Theme.spacing)
                    .padding(.bottom, Theme.spacingLarge)
            }
        }
        .navigationTitle(displayResource.category)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    isBookmarked.toggle()
                }) {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .foregroundColor(Theme.accent)
                }
            }
        }
    }
}

// MARK: - Resource Header Section
struct ResourceHeaderSection: View {
    let resource: MockResource
    
    var body: some View {
        ZStack {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            resource.backgroundColor.opacity(0.6),
                            resource.backgroundColor.opacity(0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 200)
            
            VStack(spacing: Theme.spacing) {
                Image(systemName: resource.iconName)
                    .font(.system(size: 60))
                    .foregroundColor(.white)
                
                Text(resource.title)
                    .font(Theme.title(24))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.spacing)
            }
        }
    }
}

// MARK: - Resource Metadata
struct ResourceMetadata: View {
    let resource: MockResource
    
    var body: some View {
        HStack(spacing: Theme.spacingLarge) {
            HStack(spacing: Theme.spacingSmall) {
                Image(systemName: "clock")
                    .foregroundColor(Theme.muted)
                Text(resource.readTime)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
            }
            
            HStack(spacing: Theme.spacingSmall) {
                Image(systemName: "person.circle")
                    .foregroundColor(Theme.muted)
                Text(resource.author)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
            }
            
            Spacer()
            
            Text(resource.category)
                .font(Theme.caption())
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(resource.backgroundColor)
                .cornerRadius(Theme.pillCorner)
        }
        .padding(Theme.spacing)
        .cardStyle()
    }
}

// MARK: - Resource Content
struct ResourceContent: View {
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            Text(content)
                .font(Theme.body(16))
                .foregroundColor(Theme.textPrimary)
                .lineSpacing(6)
        }
        .padding(Theme.spacing)
        .cardStyle()
    }
}

// MARK: - Resource Actions
struct ResourceActions: View {
    @Binding var isBookmarked: Bool
    @State private var showShareSheet = false
    
    var body: some View {
        VStack(spacing: Theme.spacing) {
            Button(action: {
                isBookmarked.toggle()
            }) {
                HStack {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                    Text(isBookmarked ? "Bookmarked" : "Bookmark for Later")
                }
                .font(Theme.headline())
                .foregroundColor(isBookmarked ? .white : Theme.accent)
                .frame(maxWidth: .infinity)
                .padding(Theme.spacing)
                .background(isBookmarked ? Theme.accent : Theme.cardBackground)
                .cornerRadius(Theme.buttonCorner)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.buttonCorner)
                        .stroke(Theme.accent, lineWidth: 1)
                )
            }
            
            Button(action: {
                showShareSheet = true
            }) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share Resource")
                }
                .font(Theme.headline())
                .foregroundColor(Theme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(Theme.spacing)
                .background(Theme.cardBackground)
                .cornerRadius(Theme.buttonCorner)
            }
        }
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        ResourceDetailView(resource: MockStore.shared.resources[0])
    }
}

#Preview("Dark Mode") {
    NavigationStack {
        ResourceDetailView(resource: MockStore.shared.resources[0])
    }
    .preferredColorScheme(.dark)
}
