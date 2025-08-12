//
//  AttractionService.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import Foundation
import CoreLocation
import Combine

/// Service responsible for managing attraction data, including fetching, caching, and searching
class AttractionService: ObservableObject {
    // MARK: - Properties
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization
    init() {
        // Service initialization
    }
    
    // MARK: - Public Methods

    /// Fetches nearby attractions based on user location and radius
    /// - Parameters:
    ///   - location: User's current location
    ///   - radius: Search radius in meters
    /// - Returns: Array of nearby attractions
    func fetchNearbyAttractions(location: CLLocation, radius: Double) async throws -> [Attraction] {
        // Try backend first; fall back to mock data for offline/dev
        do {
            let km = max(0.1, radius / 1000.0)
            let attractions = try await BackendAPIService.shared.fetchNearbyAttractions(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                radiusKilometers: km
            )
            // Fallback if backend returns no data
            if attractions.isEmpty {
                return generateMockAttractions(near: location, radius: radius)
            }
            return attractions
        } catch {
            print("[AttractionService] Backend fetch failed: \(error)")
            return generateMockAttractions(near: location, radius: radius)
        }
    }

    /// Fetches popular NYC attractions
    /// - Parameter limit: Maximum number of attractions to return
    /// - Returns: Array of popular attractions
    func fetchPopularAttractions(limit: Int = 10) async throws -> [Attraction] {
        // Return mock popular attractions
        // TODO: Implement actual API integration
        return generatePopularAttractions(limit: limit)
    }
    
    /// Fetches trending attractions based on timeframe
    /// - Parameter timeframe: Time period for trending data
    /// - Returns: Array of trending attractions
    func fetchTrendingAttractions(timeframe: TrendingTimeframe) async throws -> [Attraction] {
        // Return mock trending attractions
        // TODO: Implement actual analytics-based trending
        return generateTrendingAttractions(timeframe: timeframe)
    }
    
    /// Searches for attractions based on query and location
    /// - Parameters:
    ///   - query: Search query string
    ///   - location: Optional location for proximity search
    /// - Returns: Array of matching attractions
    func searchAttractions(query: String, location: CLLocation?) async throws -> [Attraction] {
        // Return mock search results
        // TODO: Implement actual search with Foursquare API
        return generateSearchResults(query: query, location: location)
    }

    // MARK: - Private Mock Data Generators

    /// Generates mock nearby attractions for development and testing
    private func generateMockAttractions(near location: CLLocation, radius: Double) -> [Attraction] {
        let mockAttractions = [
            createMockAttraction(
                name: "Central Park",
                coordinate: CLLocationCoordinate2D(latitude: 40.7829, longitude: -73.9654),
                category: .park,
                description: "A large public park in Manhattan, perfect for walking, picnicking, and outdoor activities.",
                priceRange: .free
            ),
            createMockAttraction(
                name: "Metropolitan Museum of Art",
                coordinate: CLLocationCoordinate2D(latitude: 40.7794, longitude: -73.9632),
                category: .museum,
                description: "One of the world's largest and most prestigious art museums.",
                priceRange: .moderate
            ),
            createMockAttraction(
                name: "Times Square",
                coordinate: CLLocationCoordinate2D(latitude: 40.7589, longitude: -73.9851),
                category: .landmark,
                description: "The bustling commercial intersection and entertainment center of NYC.",
                priceRange: .free
            ),
            createMockAttraction(
                name: "Brooklyn Bridge",
                coordinate: CLLocationCoordinate2D(latitude: 40.7061, longitude: -73.9969),
                category: .landmark,
                description: "Historic suspension bridge connecting Manhattan and Brooklyn.",
                priceRange: .free
            ),
            createMockAttraction(
                name: "High Line",
                coordinate: CLLocationCoordinate2D(latitude: 40.7480, longitude: -74.0048),
                category: .park,
                description: "Elevated linear park built on former railway tracks.",
                priceRange: .free
            )
        ]

        // Filter by radius
        return mockAttractions.filter { attraction in
            let attractionLocation = CLLocation(latitude: attraction.coordinate.latitude, longitude: attraction.coordinate.longitude)
            return location.distance(from: attractionLocation) <= radius
        }
    }

    private func generatePopularAttractions(limit: Int) -> [Attraction] {
        let popularAttractions = [
            createMockAttraction(
                name: "Statue of Liberty",
                coordinate: CLLocationCoordinate2D(latitude: 40.6892, longitude: -74.0445),
                category: .landmark,
                description: "Iconic symbol of freedom and democracy.",
                priceRange: .moderate,
                popularityScore: 0.98
            ),
            createMockAttraction(
                name: "Empire State Building",
                coordinate: CLLocationCoordinate2D(latitude: 40.7484, longitude: -73.9857),
                category: .landmark,
                description: "Art Deco skyscraper and NYC icon.",
                priceRange: .expensive,
                popularityScore: 0.95
            ),
            createMockAttraction(
                name: "9/11 Memorial",
                coordinate: CLLocationCoordinate2D(latitude: 40.7115, longitude: -74.0134),
                category: .landmark,
                description: "Memorial honoring victims of September 11 attacks.",
                priceRange: .free,
                popularityScore: 0.92
            )
        ]

        return Array(popularAttractions.prefix(limit))
    }

    private func generateTrendingAttractions(timeframe: TrendingTimeframe) -> [Attraction] {
        let trendingAttractions = [
            createMockAttraction(
                name: "Little Island",
                coordinate: CLLocationCoordinate2D(latitude: 40.7409, longitude: -74.0134),
                category: .park,
                description: "New floating park and performance venue.",
                priceRange: .free,
                trendingScore: 0.95
            ),
            createMockAttraction(
                name: "Summit One Vanderbilt",
                coordinate: CLLocationCoordinate2D(latitude: 40.7527, longitude: -73.9772),
                category: .entertainment,
                description: "Immersive art and observation experience.",
                priceRange: .expensive,
                trendingScore: 0.88
            )
        ]

        return trendingAttractions
    }

    private func generateSearchResults(query: String, location: CLLocation?) -> [Attraction] {
        let allAttractions = generateMockAttractions(
            near: location ?? CLLocation(latitude: 40.7589, longitude: -73.9851),
            radius: 50000 // Large radius for search
        ) + generatePopularAttractions(limit: 10)

        // Simple text matching
        return allAttractions.filter { attraction in
            attraction.name.localizedCaseInsensitiveContains(query) ||
            attraction.description.localizedCaseInsensitiveContains(query) ||
            attraction.category.displayName.localizedCaseInsensitiveContains(query)
        }
    }

    /// Helper method to create mock attractions with consistent structure
    private func createMockAttraction(
        name: String,
        coordinate: CLLocationCoordinate2D,
        category: AttractionCategory,
        description: String,
        priceRange: PriceRange,
        popularityScore: Double = 0.8,
        trendingScore: Double = 0.6
    ) -> Attraction {
        return Attraction(
            id: UUID(),
            name: name,
            coordinate: coordinate,
            description: description,
            category: category,
            photos: [], // Empty for now, will be populated by photo service
            audioNarration: nil,
            popularityScore: popularityScore,
            trendingScore: trendingScore,
            address: "\(name), New York, NY",
            website: URL(string: "https://example.com"),
            phoneNumber: "+1 (212) 555-0123",
            openingHours: nil,
            priceRange: priceRange,
            tags: [category.rawValue, "nyc", "tourist"],
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}

// MARK: - Supporting Types

/// Timeframe options for trending attraction queries
enum TrendingTimeframe: String, CaseIterable {
    case day = "day"
    case week = "week"
    case month = "month"
}
