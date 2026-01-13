//
//  Theme.swift
//  Kindred
//
//  Design system with centralized design tokens and view modifiers
//

import SwiftUI

enum Theme {
    // MARK: - Colors
    static let accent = Color(.systemBlue)
    static let background = Color(.systemBackground)
    static let cardBackground = Color(.secondarySystemBackground)
    static let muted = Color(.secondaryLabel)
    static let textPrimary = Color(.label)
    static let textSecondary = Color(.secondaryLabel)
    
    // MARK: - Spacing
    static let spacingSmall: CGFloat = 8
    static let spacing: CGFloat = 16
    static let spacingLarge: CGFloat = 24
    static let spacingXL: CGFloat = 32
    
    // MARK: - Corner Radius
    static let cardCorner: CGFloat = 14
    static let buttonCorner: CGFloat = 10
    static let pillCorner: CGFloat = 20
    
    // MARK: - Shadows
    static let shadow = Color.black.opacity(0.06)
    static let shadowRadius: CGFloat = 8
    static let shadowOffset: CGSize = CGSize(width: 0, height: 4)
    
    // MARK: - Typography
    static func title(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    
    static func headline(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    
    static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    
    static func caption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
}

// MARK: - View Modifiers
extension View {
    /// Applies consistent card styling with background, corner radius, and shadow
    func cardStyle() -> some View {
        self
            .background(Theme.cardBackground)
            .cornerRadius(Theme.cardCorner)
            .shadow(
                color: Theme.shadow,
                radius: Theme.shadowRadius,
                x: 0,
                y: Theme.shadowOffset.height
            )
    }
    
    /// Makes a view pressable with scale animation
    func pressableCard(isPressed: Bool) -> some View {
        self
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isPressed)
    }
}
