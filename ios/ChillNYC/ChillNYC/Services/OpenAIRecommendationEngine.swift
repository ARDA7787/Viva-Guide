//
//  OpenAIRecommendationEngine.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import Foundation
import CoreLocation
import Combine

// MARK: - Recommendation Engine Protocol
protocol RecommendationEngine: ObservableObject {
    func getPersonalizedRecommendations(for user: User, location: CLLocation) async throws -> [Attraction]
    func updateUserPreferences(interaction: UserInteraction) async
    func getTrendingAttractions() async throws -> [Attraction]
    func getPopularAttractions() async throws -> [Attraction]
    func initialize()
}

// MARK: - OpenAI Recommendation Engine
@MainActor
class OpenAIRecommendationEngine: RecommendationEngine {
    // MARK: - Published Properties
    @Published var isInitialized = false
    @Published var recommendationState: RecommendationState = .idle

    // MARK: - Private Properties
    private let attractionService: AttractionService
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Types
    enum RecommendationState {
        case idle
        case loading
        case loaded([Attraction])
        case error(String)
    }

    // MARK: - Initialization
    init() {
        self.attractionService = AttractionService()
    }
    
    func initialize() {
        isInitialized = true
        // Perform any necessary setup
        preloadPopularAttractions()
    }

    // MARK: - Public Methods

    /// Gets personalized recommendations for a user based on their location and preferences
    func getPersonalizedRecommendations(for user: User, location: CLLocation) async throws -> [Attraction] {
        recommendationState = .loading

        do {
            // Get nearby attractions first
            let nearbyAttractions = try await attractionService.fetchNearbyAttractions(
                location: location,
                radius: user.preferences.maxWalkingDistance
            )

            // Filter by user preferences
            let filteredAttractions = filterByUserPreferences(nearbyAttractions, preferences: user.preferences)

            // For now, return filtered attractions
            // TODO: Implement AI-powered ranking with OpenAI API
            let recommendations = filteredAttractions.sorted { $0.popularityScore > $1.popularityScore }

            recommendationState = .loaded(recommendations)
            return recommendations

        } catch {
            recommendationState = .error(error.localizedDescription)
            throw error
        }
    }
    
    /// Updates user preferences based on interaction data
    func updateUserPreferences(interaction: UserInteraction) async {
        // TODO: Implement user preference learning
        // This data will be used for future fine-tuning
        print("Recording interaction: \(interaction.type)")
    }

    /// Gets trending attractions for the current week
    func getTrendingAttractions() async throws -> [Attraction] {
        return try await attractionService.fetchTrendingAttractions(timeframe: .week)
    }

    /// Gets the most popular NYC attractions
    func getPopularAttractions() async throws -> [Attraction] {
        return try await attractionService.fetchPopularAttractions(limit: 10)
    }
    
    // MARK: - Private Methods

    /// Filters attractions based on user preferences
    private func filterByUserPreferences(_ attractions: [Attraction], preferences: UserPreferences) -> [Attraction] {
        return attractions.filter { attraction in
            // Filter by preferred categories
            if !preferences.preferredCategories.isEmpty {
                guard preferences.preferredCategories.contains(attraction.category) else { return false }
            }

            // Filter by price range
            guard preferences.preferredPriceRange.contains(attraction.priceRange) else { return false }

            // Filter by accessibility needs if specified
            if !preferences.accessibilityNeeds.isEmpty {
                // TODO: Implement accessibility filtering
                // For now, we'll assume all attractions meet basic accessibility
            }

            return true
        }
    }

    /// Preloads popular attractions for better performance
    private func preloadPopularAttractions() {
        Task {
            do {
                _ = try await getPopularAttractions()
            } catch {
                print("Failed to preload popular attractions: \(error)")
            }
        }
    }
    
    private func preloadPopularAttractions() {
        Task {
            do {
                _ = try await getPopularAttractions()
            } catch {
                print("Failed to preload popular attractions: \(error)")
            }
        }
    }

    // MARK: - Future Model Swapping Support

    /// Allows switching to a custom fine-tuned model in the future
    func switchToCustomModel(_ model: Any) {
        // TODO: Implement custom model integration
        // This method allows easy swapping to a custom fine-tuned model
        print("Custom model integration coming soon")
    }
}

// MARK: - Supporting Types

/// Represents user interaction data for analytics and future ML training
struct UserInteraction {
    let userId: String
    let attractionId: UUID
    let type: InteractionType
    let timestamp: Date

    enum InteractionType {
        case view
        case favorite
        case visit
        case share
        case rate(Int)
        case skip
    }
}
