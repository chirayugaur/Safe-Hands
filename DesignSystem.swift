import SwiftUI
import UIKit

// MARK: - Kindred Premium Design System
/// The single source of truth for the "Kindred Premium" look.
/// Usage: Color.Kindred.primary or .modifier(GlassModifier())
enum KindredDesignSystem {
    
    // MARK: - Colors (The Emotional Palette)
    enum Colors {
        // Primary Brand Gradient (Soft Indigo -> Warm Purple)
        static let primaryGradient = LinearGradient(
            colors: [Color(hex: "6366F1"), Color(hex: "8B5CF6")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        // Secondary/Accent Gradient (Fresh Teal -> Mint)
        static let accentGradient = LinearGradient(
            colors: [Color(hex: "2DD4BF"), Color(hex: "34D399")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        // The "Hero" Background (Subtle pastel mesh for pages)
        // Used via .background(KindredDesignSystem.Colors.mainBackground)
        static let mainBackground = LinearGradient(
            colors: [Color(hex: "F8FAFC"), Color(hex: "F1F5F9")],
            startPoint: .top,
            endPoint: .bottom
        )
        
        static let textDark = Color(hex: "1E293B") // Slate 800 - Softer than black
        static let textGray = Color(hex: "64748B") // Slate 500
        static let success = Color(hex: "10B981")  // Emerald
        static let error = Color(hex: "EF4444")    // Red
    }
    
    // MARK: - Typography (The Voice)
    enum Fonts {
        static func dragonTitle(size: CGFloat = 34) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }
        
        static func heading(size: CGFloat = 22) -> Font {
            .system(size: size, weight: .semibold, design: .rounded)
        }
        
        static func body(size: CGFloat = 16) -> Font {
            .system(size: size, weight: .medium, design: .default) // Default reads better for long text
        }
    }
}

// MARK: - View Modifiers (The Magic)

struct GlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    var opacity: CGFloat = 0.6
    
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial.opacity(opacity)) // The blur
            .cornerRadius(cornerRadius)
            .overlay(
                // The "Frost" Border - Critical for the premium feel
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(.white.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 15, x: 0, y: 10) // Soft depth
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .onChange(of: configuration.isPressed) { isPressed in
                if isPressed {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            }
    }
}

// MARK: - Extensions

extension View {
    func glassCard(cornerRadius: CGFloat = 20) -> some View {
        self.modifier(GlassModifier(cornerRadius: cornerRadius))
    }
    
    func kindredTitle() -> some View {
        self.font(KindredDesignSystem.Fonts.dragonTitle())
            .foregroundColor(KindredDesignSystem.Colors.textDark)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
