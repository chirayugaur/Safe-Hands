//
//  ResourceCard.swift
//  Kindred
//
//  Resource card component with icon area and content
//

import SwiftUI

struct ResourceCard: View {
    let resource: MockResource
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Icon area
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
                    .frame(height: 100)
                
                Image(systemName: resource.iconName)
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
            .clipShape(
                .rect(
                    topLeadingRadius: Theme.cardCorner,
                    topTrailingRadius: Theme.cardCorner
                )
            )
            
            // Content area
            VStack(alignment: .leading, spacing: 8) {
                Text(resource.title)
                    .font(Theme.headline(15))
                    .foregroundColor(Theme.textPrimary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text(resource.category)
                    .font(Theme.caption())
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.accent)
                    .cornerRadius(Theme.pillCorner)
            }
            .padding(Theme.spacing)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cardCorner)
        .shadow(
            color: Theme.shadow,
            radius: Theme.shadowRadius,
            x: 0,
            y: Theme.shadowOffset.height
        )
        .frame(width: 250)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(resource.title), \(resource.category)")
        .accessibilityHint("Tap to view resource details")
    }
}

// MARK: - Previews
#Preview("Single Resource") {
    ResourceCard(resource: MockStore.shared.resources[0])
        .padding()
}

#Preview("Multiple Resources") {
    ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: Theme.spacing) {
            ForEach(MockStore.shared.resources.prefix(4)) { resource in
                ResourceCard(resource: resource)
            }
        }
        .padding()
    }
}

#Preview("All Resources") {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 250))], spacing: Theme.spacing) {
            ForEach(MockStore.shared.resources) { resource in
                ResourceCard(resource: resource)
            }
        }
        .padding()
    }
}

#Preview("Dark Mode") {
    ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: Theme.spacing) {
            ForEach(MockStore.shared.resources.prefix(3)) { resource in
                ResourceCard(resource: resource)
            }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}

#Preview("Large Text") {
    ResourceCard(resource: MockStore.shared.resources[0])
        .padding()
        .environment(\.sizeCategory, .accessibilityExtraExtraLarge)
}
