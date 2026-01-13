import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authService: AuthenticationService
    @EnvironmentObject var providerVM: ProviderViewModel
    @EnvironmentObject var resourceVM: ResourceViewModel
    
    init() {
        // Configure tab bar appearance
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = UIColor.systemBackground
        
        // Apply appearance
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
    
    var body: some View {
        TabView {
            NavigationStack {
                HomeView()
                    .navigationTitle("Home")
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            
            NavigationStack {
                ProviderDirectoryView()
            }
            .tabItem { Label("Providers", systemImage: "stethoscope") }
            
            NavigationStack {
                EnhancedAppointmentsView()
            }
            .tabItem { Label("Journey", systemImage: "calendar") }
            
            NavigationStack {
                EnhancedResourcesView()
            }
            .tabItem { Label("Learn", systemImage: "book.fill") }
            
            NavigationStack {
                EnhancedProfileView()
            }
            .tabItem { Label("Family", systemImage: "person.circle.fill") }
        }
        .tint(Theme.accent)
    }
}

#Preview {
    MainTabView()
}
