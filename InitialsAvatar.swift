//
//  InitialsAvatar.swift
//  Kindred
//
//  Circular avatar component displaying user initials with gradient background
//

import SwiftUI

struct InitialsAvatar: View {
    let name: String
    let size: CGFloat
    let backgroundColor: Color
    
    /// Extracts initials from name (first letter of first two words)
    private var initials: String {
        let components = name.components(separatedBy: " ")
        let firstTwo = components.prefix(2)
        let letters = firstTwo.compactMap { $0.first }
        return letters.map { String($0) }.joined().uppercased()
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            backgroundColor.opacity(0.8),
                            backgroundColor.opacity(0.4)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
            
            Text(initials)
                .font(.system(size: size * 0.4, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
        }
        .accessibilityLabel("Avatar for \(name)")
    }
}

// MARK: - Previews
#Preview("Single Name") {
    InitialsAvatar(name: "Priya", size: 80, backgroundColor: .blue)
}

#Preview("Full Name") {
    InitialsAvatar(name: "Dr. Anjali Mehta", size: 80, backgroundColor: .purple)
}

#Preview("Different Sizes") {
    HStack(spacing: 20) {
        InitialsAvatar(name: "Priya Sharma", size: 40, backgroundColor: .blue)
        InitialsAvatar(name: "Rajesh Kumar", size: 60, backgroundColor: .green)
        InitialsAvatar(name: "Anjali Mehta", size: 80, backgroundColor: .orange)
        InitialsAvatar(name: "Vikram Singh", size: 100, backgroundColor: .purple)
    }
    .padding()
}

#Preview("Different Colors") {
    HStack(spacing: 20) {
        InitialsAvatar(name: "User One", size: 70, backgroundColor: .blue)
        InitialsAvatar(name: "User Two", size: 70, backgroundColor: .green)
        InitialsAvatar(name: "User Three", size: 70, backgroundColor: .orange)
        InitialsAvatar(name: "User Four", size: 70, backgroundColor: .pink)
    }
    .padding()
}

#Preview("Dark Mode") {
    VStack(spacing: 20) {
        InitialsAvatar(name: "Priya Sharma", size: 80, backgroundColor: .blue)
        InitialsAvatar(name: "Rajesh Kumar", size: 80, backgroundColor: .green)
    }
    .padding()
    .preferredColorScheme(.dark)
}
