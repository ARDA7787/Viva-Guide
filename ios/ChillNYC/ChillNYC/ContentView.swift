//
//  ContentView.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authenticationService: AuthenticationService
    
    var body: some View {
        Group {
            if authenticationService.isAuthenticated {
                MainTabView()
            } else {
                WelcomeView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authenticationService.isAuthenticated)
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MapView()
                .tabItem {
                    Image(systemName: "map.fill")
                    Text("Map")
                }
                .tag(0)
            
            DiscoverView()
                .tabItem {
                    Image(systemName: "star.fill")
                    Text("Discover")
                }
                .tag(1)
            
            SearchView()
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Search")
                }
                .tag(2)
        }
        .accentColor(Color.chillPrimary)
        .onAppear {
            setupTabBarAppearance()
        }
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

struct WelcomeView: View {
    @EnvironmentObject var authenticationService: AuthenticationService
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.chillPrimary, Color.chillTeal]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // App logo and title
                VStack(spacing: 20) {
                    Image(systemName: "location.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.white)
                    
                    Text("Chill NYC")
                        .font(.chillTitle)
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                    
                    Text("Discover NYC's hidden gems with AI-powered recommendations")
                        .font(.chillBody)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                Spacer()
                
                // Sign in button
                VStack(spacing: 16) {
                    Button(action: {
                        authenticationService.signInWithApple()
                    }) {
                        HStack {
                            Image(systemName: "applelogo")
                                .font(.title2)
                            Text("Continue with Apple")
                                .font(.chillHeadline)
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white)
                        .cornerRadius(28)
                    }
                    .padding(.horizontal, 40)
                    
                    Text("Your privacy is protected with Apple Sign-in")
                        .font(.chillCaption)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthenticationService())
        .environmentObject(LocationService())
        .environmentObject(OpenAIRecommendationEngine())
}
