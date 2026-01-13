//
//  ProviderCard.swift
//  Kindred
//
//  Provider card component with avatar, details, and rating
//

import SwiftUI

struct ProviderCard: View {
    let provider: MockProvider
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            // Avatar
            InitialsAvatar(
                name: provider.name,
                size: 70,
                backgroundColor: provider.avatarColor
            )
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                // Name with verified badge
                HStack(spacing: 4) {
                    Text(provider.name)
                        .font(Theme.headline())
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(1)
                    
                    if provider.isVerified {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(Theme.accent)
                            .font(Theme.caption())
                    }
                }
                
                // Specialty
                Text(provider.specialty)
                    .font(Theme.caption())
                    .foregroundColor(Theme.muted)
                    .lineLimit(1)
                
                // Location
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(Theme.caption())
                        .foregroundColor(.red)
                    
                    Text(provider.location)
                        .font(Theme.caption())
                        .foregroundColor(Theme.muted)
                        .lineLimit(1)
                }
                
                // Rating
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(Theme.caption())
                    
                    Text(String(format: "%.1f", provider.rating))
                        .font(Theme.caption())
                        .foregroundColor(Theme.textPrimary)
                    
                    Text("(\(provider.reviewCount))")
                        .font(Theme.caption())
                        .foregroundColor(Theme.muted)
                }
            }
            
            Spacer()
        }
        .padding(Theme.spacing)
        .cardStyle()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(provider.name), \(provider.specialty), rated \(provider.rating) stars")
        .accessibilityHint("Tap to view provider details")
    }
}

// MARK: - Previews
#Preview("Single Provider") {
    ProviderCard(provider: MockStore.shared.providers[0])
        .padding()
}

#Preview("Verified Provider") {
    ProviderCard(provider: MockStore.shared.providers[1])
        .padding()
}

#Preview("Unverified Provider") {
    ProviderCard(provider: MockStore.shared.providers[3])
        .padding()
}

#Preview("Multiple Providers") {
    ScrollView {
        VStack(spacing: Theme.spacing) {
            ForEach(MockStore.shared.providers) { provider in
                ProviderCard(provider: provider)
            }
        }
        .padding()
    }
}

#Preview("Dark Mode") {
    VStack(spacing: Theme.spacing) {
        ProviderCard(provider: MockStore.shared.providers[0])
        ProviderCard(provider: MockStore.shared.providers[1])
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("Large Text") {
    ProviderCard(provider: MockStore.shared.providers[0])
        .padding()
        .environment(\.sizeCategory, .accessibilityExtraExtraLarge)
}
