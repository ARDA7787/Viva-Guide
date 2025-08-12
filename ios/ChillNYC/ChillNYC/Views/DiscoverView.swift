//
//  DiscoverView.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import SwiftUI

struct DiscoverView: View {
    @EnvironmentObject var recommendationEngine: OpenAIRecommendationEngine
    @EnvironmentObject var authenticationService: AuthenticationService
    @EnvironmentObject var locationService: LocationService
    
    @State private var selectedSection: DiscoverSection = .popular
    @State private var popularAttractions: [Attraction] = []
    @State private var trendingAttractions: [Attraction] = []
    @State private var personalizedAttractions: [Attraction] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    enum DiscoverSection: String, CaseIterable {
        case popular = "Popular"
        case trending = "Trending"
        case forYou = "For You"
        
        var iconName: String {
            switch self {
            case .popular: return "star.fill"
            case .trending: return "chart.line.uptrend.xyaxis"
            case .forYou: return "person.fill"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Segmented Control
                segmentedControl
                
                // Content
                ScrollView {
                    LazyVStack(spacing: ChillSpacing.md) {
                        switch selectedSection {
                        case .popular:
                            attractionGrid(popularAttractions, emptyMessage: "Loading popular attractions...")
                        case .trending:
                            attractionGrid(trendingAttractions, emptyMessage: "Loading trending attractions...")
                        case .forYou:
                            if authenticationService.isAuthenticated {
                                attractionGrid(personalizedAttractions, emptyMessage: "Creating personalized recommendations...")
                            } else {
                                signInPrompt
                            }
                        }
                    }
                    .padding(ChillSpacing.md)
                }
                .refreshable {
                    await refreshContent()
                }
            }
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                loadInitialContent()
            }
            .onChange(of: selectedSection) { _, _ in
                loadSectionContent()
            }
        }
    }
    
    // MARK: - UI Components
    
    private var segmentedControl: some View {
        HStack(spacing: 0) {
            ForEach(DiscoverSection.allCases, id: \.self) { section in
                Button(action: {
                    withAnimation(.spring()) {
                        selectedSection = section
                    }
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: section.iconName)
                            .font(.title3)
                        
                        Text(section.rawValue)
                            .font(.chillCaption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(selectedSection == section ? .chillPrimary : .chillTextSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ChillSpacing.sm)
                }
            }
        }
        .background(Color.chillSecondaryBackground)
        .cornerRadius(ChillRadius.md)
        .padding(.horizontal, ChillSpacing.md)
        .padding(.top, ChillSpacing.sm)
    }
    
    private func attractionGrid(_ attractions: [Attraction], emptyMessage: String) -> some View {
        Group {
            if attractions.isEmpty {
                if isLoading {
                    loadingView(message: emptyMessage)
                } else if let error = errorMessage {
                    errorView(message: error)
                } else {
                    emptyStateView(message: emptyMessage)
                }
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: ChillSpacing.md) {
                    ForEach(attractions) { attraction in
                        DiscoverAttractionCard(attraction: attraction)
                    }
                }
            }
        }
    }
    
    private var signInPrompt: some View {
        VStack(spacing: ChillSpacing.lg) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(.chillTeal)
            
            VStack(spacing: ChillSpacing.sm) {
                Text("Personalized Recommendations")
                    .font(.chillHeadline)
                    .foregroundColor(.chillTextPrimary)
                
                Text("Sign in to get AI-powered recommendations tailored just for you")
                    .font(.chillBody)
                    .foregroundColor(.chillTextSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: {
                authenticationService.signInWithApple()
            }) {
                HStack {
                    Image(systemName: "applelogo")
                    Text("Sign in with Apple")
                        .fontWeight(.medium)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.black)
                .cornerRadius(ChillRadius.md)
            }
        }
        .padding(ChillSpacing.xl)
        .background(Color.chillSecondaryBackground)
        .cornerRadius(ChillRadius.lg)
    }
    
    private func loadingView(message: String) -> some View {
        VStack(spacing: ChillSpacing.md) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(.chillPrimary)
            
            Text(message)
                .font(.chillBody)
                .foregroundColor(.chillTextSecondary)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
    
    private func errorView(message: String) -> some View {
        VStack(spacing: ChillSpacing.md) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(.chillError)
            
            Text("Something went wrong")
                .font(.chillHeadline)
                .foregroundColor(.chillTextPrimary)
            
            Text(message)
                .font(.chillBody)
                .foregroundColor(.chillTextSecondary)
                .multilineTextAlignment(.center)
            
            Button("Try Again") {
                loadSectionContent()
            }
            .foregroundColor(.chillPrimary)
            .font(.chillBodyEmphasized)
        }
        .padding(ChillSpacing.xl)
        .frame(maxWidth: .infinity, minHeight: 200)
    }
    
    private func emptyStateView(message: String) -> some View {
        VStack(spacing: ChillSpacing.md) {
            Image(systemName: "map.fill")
                .font(.system(size: 48))
                .foregroundColor(.chillTeal)
            
            Text("No attractions found")
                .font(.chillHeadline)
                .foregroundColor(.chillTextPrimary)
            
            Text(message)
                .font(.chillBody)
                .foregroundColor(.chillTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(ChillSpacing.xl)
        .frame(maxWidth: .infinity, minHeight: 200)
    }
    
    // MARK: - Data Loading
    
    private func loadInitialContent() {
        loadSectionContent()
    }
    
    private func loadSectionContent() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                switch selectedSection {
                case .popular:
                    let attractions = try await recommendationEngine.getPopularAttractions()
                    await MainActor.run {
                        popularAttractions = attractions
                        isLoading = false
                    }
                    
                case .trending:
                    let attractions = try await recommendationEngine.getTrendingAttractions()
                    await MainActor.run {
                        trendingAttractions = attractions
                        isLoading = false
                    }
                    
                case .forYou:
                    if let user = authenticationService.currentUser,
                       let location = locationService.currentLocation {
                        let attractions = try await recommendationEngine.getPersonalizedRecommendations(
                            for: user,
                            location: location
                        )
                        await MainActor.run {
                            personalizedAttractions = attractions
                            isLoading = false
                        }
                    } else {
                        await MainActor.run {
                            isLoading = false
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }
    
    @MainActor
    private func refreshContent() async {
        // Clear current data
        switch selectedSection {
        case .popular:
            popularAttractions = []
        case .trending:
            trendingAttractions = []
        case .forYou:
            personalizedAttractions = []
        }
        
        // Reload
        loadSectionContent()
    }
}

// MARK: - Discover Attraction Card
struct DiscoverAttractionCard: View {
    let attraction: Attraction
    @State private var showingDetail = false
    
    var body: some View {
        Button(action: {
            showingDetail = true
        }) {
            VStack(alignment: .leading, spacing: ChillSpacing.sm) {
                // Image placeholder
                RoundedRectangle(cornerRadius: ChillRadius.md)
                    .fill(Color.chillTeal.opacity(0.3))
                    .frame(height: 120)
                    .overlay(
                        Image(systemName: attraction.category.iconName)
                            .font(.system(size: 32))
                            .foregroundColor(.chillTeal)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(attraction.name)
                        .font(.chillCallout)
                        .fontWeight(.medium)
                        .foregroundColor(.chillTextPrimary)
                        .lineLimit(2)
                    
                    Text(attraction.category.displayName)
                        .font(.chillCaption)
                        .foregroundColor(.chillTextSecondary)
                    
                    HStack {
                        Text(attraction.priceRange.displayName)
                            .font(.chillCaption2)
                            .foregroundColor(.chillOrange)
                        
                        Spacer()
                        
                        Text(attraction.formattedDistance(userLocation: locationService.currentLocation))
                            .font(.chillCaption2)
                            .foregroundColor(.chillTextTertiary)
                    }
                }
                .padding(.horizontal, ChillSpacing.xs)
            }
            .padding(ChillSpacing.sm)
            .background(Color.chillBackground)
            .cornerRadius(ChillRadius.md)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingDetail) {
            AttractionDetailView(attraction: attraction)
        }
    }
}

#Preview {
    DiscoverView()
        .environmentObject(OpenAIRecommendationEngine())
        .environmentObject(AuthenticationService())
        .environmentObject(LocationService())
}
