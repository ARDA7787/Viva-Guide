//
//  Datamodels.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import Foundation
import CoreLocation
import CloudKit

// MARK: - Core Data Models

/// Represents a heritage site or attraction in NYC
struct Attraction: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let coordinate: CLLocationCoordinate2D
    let description: String
    let category: AttractionCategory
    let photos: [Photo]
    let audioNarration: AudioNarration?
    let popularityScore: Double // 0.0 to 1.0
    let trendingScore: Double // 0.0 to 1.0
    let address: String
    let website: URL?
    let phoneNumber: String?
    let openingHours: OpeningHours?
    let priceRange: PriceRange
    let tags: [String]
    let createdAt: Date
    let updatedAt: Date
    
    // MARK: - Computed Properties
    
    /// Returns formatted distance from user location
    func formattedDistance(userLocation: CLLocation?) -> String {
        guard let userLocation = userLocation else { return "Unknown distance" }
        
        let attractionLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let distance = userLocation.distance(from: attractionLocation)
        
        if distance < 1000 {
            return String(format: "%.0f m", distance)
        } else {
            return String(format: "%.1f km", distance / 1000)
        }
    }
    
    /// Returns estimated walking time from user location
    func estimatedWalkingTime(userLocation: CLLocation?) -> String {
        guard let userLocation = userLocation else { return "Unknown time" }
        
        let attractionLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let distance = userLocation.distance(from: attractionLocation)
        
        // Assuming average walking speed of 5 km/h (1.39 m/s)
        let walkingTimeSeconds = distance / 1.39
        let walkingTimeMinutes = Int(walkingTimeSeconds / 60)
        
        if walkingTimeMinutes < 1 {
            return "< 1 min walk"
        } else if walkingTimeMinutes < 60 {
            return "\(walkingTimeMinutes) min walk"
        } else {
            let hours = walkingTimeMinutes / 60
            let minutes = walkingTimeMinutes % 60
            return "\(hours)h \(minutes)m walk"
        }
    }
    
    // MARK: - Hashable Conformance
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: Attraction, rhs: Attraction) -> Bool {
        return lhs.id == rhs.id
    }
}

// MARK: - CLLocationCoordinate2D Codable Extension

extension CLLocationCoordinate2D: Codable {
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(latitude, forKey: .latitude)
        try container.encode(longitude, forKey: .longitude)
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let latitude = try container.decode(Double.self, forKey: .latitude)
        let longitude = try container.decode(Double.self, forKey: .longitude)
        self.init(latitude: latitude, longitude: longitude)
    }
    
    private enum CodingKeys: String, CodingKey {
        case latitude, longitude
    }
}

/// Categories for different types of attractions
enum AttractionCategory: String, CaseIterable, Codable {
    case museum = "museum"
    case park = "park"
    case landmark = "landmark"
    case restaurant = "restaurant"
    case entertainment = "entertainment"
    case shopping = "shopping"
    case historical = "historical"
    case cultural = "cultural"
    case religious = "religious"
    case architecture = "architecture"
    case nature = "nature"
    case sports = "sports"
    case nightlife = "nightlife"
    case education = "education"
    case transportation = "transportation"
    
    var displayName: String {
        switch self {
        case .museum: return "Museum"
        case .park: return "Park"
        case .landmark: return "Landmark"
        case .restaurant: return "Restaurant"
        case .entertainment: return "Entertainment"
        case .shopping: return "Shopping"
        case .historical: return "Historical"
        case .cultural: return "Cultural"
        case .religious: return "Religious"
        case .architecture: return "Architecture"
        case .nature: return "Nature"
        case .sports: return "Sports"
        case .nightlife: return "Nightlife"
        case .education: return "Education"
        case .transportation: return "Transportation"
        }
    }
    
    var iconName: String {
        switch self {
        case .museum: return "building.columns"
        case .park: return "tree"
        case .landmark: return "star"
        case .restaurant: return "fork.knife"
        case .entertainment: return "theatermasks"
        case .shopping: return "bag"
        case .historical: return "clock"
        case .cultural: return "paintbrush"
        case .religious: return "building"
        case .architecture: return "building.2"
        case .nature: return "leaf"
        case .sports: return "sportscourt"
        case .nightlife: return "moon.stars"
        case .education: return "graduationcap"
        case .transportation: return "tram"
        }
    }
    
    var color: String {
        switch self {
        case .museum: return "chillPrimary"
        case .park: return "chillTeal"
        case .landmark: return "chillOrange"
        case .restaurant: return "chillError"
        case .entertainment: return "chillPrimary"
        case .shopping: return "chillOrange"
        case .historical: return "chillGray"
        case .cultural: return "chillTeal"
        case .religious: return "chillPrimary"
        case .architecture: return "chillGray"
        case .nature: return "chillTeal"
        case .sports: return "chillOrange"
        case .nightlife: return "chillPrimary"
        case .education: return "chillPrimary"
        case .transportation: return "chillGray"
        }
    }
}

/// Price range for attractions
enum PriceRange: String, CaseIterable, Codable {
    case free = "free"
    case budget = "budget"        // $1-15
    case moderate = "moderate"    // $16-50
    case expensive = "expensive"  // $51-100
    case luxury = "luxury"        // $100+

    var displayName: String {
        switch self {
        case .free: return "Free"
        case .budget: return "$"
        case .moderate: return "$$"
        case .expensive: return "$$$"
        case .luxury: return "$$$$"
        }
    }

    var description: String {
        switch self {
        case .free: return "Free"
        case .budget: return "$1 - $15"
        case .moderate: return "$16 - $50"
        case .expensive: return "$51 - $100"
        case .luxury: return "$100+"
        }
    }

    var priceLevel: Int {
        switch self {
        case .free: return 0
        case .budget: return 1
        case .moderate: return 2
        case .expensive: return 3
        case .luxury: return 4
        }
    }
}

/// Photo associated with an attraction
struct Photo: Identifiable, Codable, Hashable {
    let id: UUID
    let url: URL
    let caption: String?
    let photographer: String?
    let createdAt: Date
    let width: Int?
    let height: Int?
    let isHero: Bool // Main photo for the attraction

    init(id: UUID = UUID(), url: URL, caption: String? = nil, photographer: String? = nil, createdAt: Date = Date(), width: Int? = nil, height: Int? = nil, isHero: Bool = false) {
        self.id = id
        self.url = url
        self.caption = caption
        self.photographer = photographer
        self.createdAt = createdAt
        self.width = width
        self.height = height
        self.isHero = isHero
    }
}

/// Audio narration for an attraction
struct AudioNarration: Identifiable, Codable, Hashable {
    let id: UUID
    let url: URL
    let duration: TimeInterval
    let narrator: String?
    let language: String
    let transcript: String?
    let createdAt: Date

    init(id: UUID = UUID(), url: URL, duration: TimeInterval, narrator: String? = nil, language: String = "en", transcript: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.url = url
        self.duration = duration
        self.narrator = narrator
        self.language = language
        self.transcript = transcript
        self.createdAt = createdAt
    }

    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

/// Opening hours for an attraction
struct OpeningHours: Codable, Hashable {
    let monday: DayHours?
    let tuesday: DayHours?
    let wednesday: DayHours?
    let thursday: DayHours?
    let friday: DayHours?
    let saturday: DayHours?
    let sunday: DayHours?
    let specialHours: [SpecialHours]

    init(monday: DayHours? = nil, tuesday: DayHours? = nil, wednesday: DayHours? = nil, thursday: DayHours? = nil, friday: DayHours? = nil, saturday: DayHours? = nil, sunday: DayHours? = nil, specialHours: [SpecialHours] = []) {
        self.monday = monday
        self.tuesday = tuesday
        self.wednesday = wednesday
        self.thursday = thursday
        self.friday = friday
        self.saturday = saturday
        self.sunday = sunday
        self.specialHours = specialHours
    }

    /// Returns opening hours for today
    var todayHours: DayHours? {
        let calendar = Calendar.current
        let today = calendar.component(.weekday, from: Date())

        switch today {
        case 1: return sunday
        case 2: return monday
        case 3: return tuesday
        case 4: return wednesday
        case 5: return thursday
        case 6: return friday
        case 7: return saturday
        default: return nil
        }
    }

    /// Returns if the attraction is currently open
    var isCurrentlyOpen: Bool {
        guard let todayHours = todayHours else { return false }

        let now = Date()
        let calendar = Calendar.current
        let currentTime = calendar.dateComponents([.hour, .minute], from: now)

        guard let currentHour = currentTime.hour,
              let currentMinute = currentTime.minute else { return false }

        let currentMinutes = currentHour * 60 + currentMinute

        return todayHours.periods.contains { period in
            let openMinutes = period.openTime.hour * 60 + period.openTime.minute
            let closeMinutes = period.closeTime.hour * 60 + period.closeTime.minute

            if closeMinutes > openMinutes {
                // Same day
                return currentMinutes >= openMinutes && currentMinutes < closeMinutes
            } else {
                // Crosses midnight
                return currentMinutes >= openMinutes || currentMinutes < closeMinutes
            }
        }
    }
}

/// Hours for a specific day
struct DayHours: Codable, Hashable {
    let periods: [TimePeriod]
    let isClosed: Bool

    init(periods: [TimePeriod] = [], isClosed: Bool = false) {
        self.periods = periods
        self.isClosed = isClosed
    }

    static let closed = DayHours(isClosed: true)

    static func open(from openTime: TimeOfDay, to closeTime: TimeOfDay) -> DayHours {
        return DayHours(periods: [TimePeriod(openTime: openTime, closeTime: closeTime)])
    }
}

/// Time period within a day
struct TimePeriod: Codable, Hashable {
    let openTime: TimeOfDay
    let closeTime: TimeOfDay

    init(openTime: TimeOfDay, closeTime: TimeOfDay) {
        self.openTime = openTime
        self.closeTime = closeTime
    }
}

/// Time of day representation
struct TimeOfDay: Codable, Hashable {
    let hour: Int
    let minute: Int

    init(hour: Int, minute: Int) {
        self.hour = hour
        self.minute = minute
    }

    var formatted: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short

        let calendar = Calendar.current
        let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
        return formatter.string(from: date)
    }
}

/// Special hours for holidays or events
struct SpecialHours: Codable, Hashable {
    let date: Date
    let hours: DayHours?
    let note: String?

    init(date: Date, hours: DayHours? = nil, note: String? = nil) {
        self.date = date
        self.hours = hours
        self.note = note
    }
}

// MARK: - User Models

/// User model for authentication and preferences
struct User: Identifiable, Codable {
    let id: String
    let appleID: String
    let fullName: PersonNameComponents?
    let email: String?
    var preferences: UserPreferences
    var visitHistory: [VisitRecord]
    var favoriteCategories: [AttractionCategory]
    let createdAt: Date
    var lastActiveAt: Date

    init(id: String, appleID: String, fullName: PersonNameComponents? = nil, email: String? = nil, preferences: UserPreferences = UserPreferences(), visitHistory: [VisitRecord] = [], favoriteCategories: [AttractionCategory] = [], createdAt: Date = Date(), lastActiveAt: Date = Date()) {
        self.id = id
        self.appleID = appleID
        self.fullName = fullName
        self.email = email
        self.preferences = preferences
        self.visitHistory = visitHistory
        self.favoriteCategories = favoriteCategories
        self.createdAt = createdAt
        self.lastActiveAt = lastActiveAt
    }
}

/// User preferences for personalization
struct UserPreferences: Codable {
    var preferredCategories: [AttractionCategory]
    var preferredPriceRange: [PriceRange]
    var maxWalkingDistance: Double // in meters
    var accessibilityNeeds: [AccessibilityNeed]
    var languagePreference: String
    var notificationsEnabled: Bool
    var locationSharingEnabled: Bool
    var offlineContentEnabled: Bool

    init(preferredCategories: [AttractionCategory] = [], preferredPriceRange: [PriceRange] = PriceRange.allCases, maxWalkingDistance: Double = 2000, accessibilityNeeds: [AccessibilityNeed] = [], languagePreference: String = "en", notificationsEnabled: Bool = true, locationSharingEnabled: Bool = true, offlineContentEnabled: Bool = false) {
        self.preferredCategories = preferredCategories
        self.preferredPriceRange = preferredPriceRange
        self.maxWalkingDistance = maxWalkingDistance
        self.accessibilityNeeds = accessibilityNeeds
        self.languagePreference = languagePreference
        self.notificationsEnabled = notificationsEnabled
        self.locationSharingEnabled = locationSharingEnabled
        self.offlineContentEnabled = offlineContentEnabled
    }
}

/// Accessibility needs for users
enum AccessibilityNeed: String, CaseIterable, Codable {
    case wheelchairAccessible = "wheelchair_accessible"
    case visuallyImpaired = "visually_impaired"
    case hearingImpaired = "hearing_impaired"
    case mobilityAssistance = "mobility_assistance"
    case cognitiveSupport = "cognitive_support"

    var displayName: String {
        switch self {
        case .wheelchairAccessible: return "Wheelchair Accessible"
        case .visuallyImpaired: return "Visual Assistance"
        case .hearingImpaired: return "Hearing Assistance"
        case .mobilityAssistance: return "Mobility Assistance"
        case .cognitiveSupport: return "Cognitive Support"
        }
    }

    var iconName: String {
        switch self {
        case .wheelchairAccessible: return "figure.roll"
        case .visuallyImpaired: return "eye.slash"
        case .hearingImpaired: return "ear.badge.checkmark"
        case .mobilityAssistance: return "figure.walk"
        case .cognitiveSupport: return "brain.head.profile"
        }
    }
}

/// Record of user visit to an attraction
struct VisitRecord: Identifiable, Codable {
    let id: UUID
    let attractionId: UUID
    let attractionName: String
    let visitDate: Date
    let duration: TimeInterval?
    let rating: Int? // 1-5 stars
    let notes: String?
    let photos: [Photo]
    let sharedWithFriends: Bool

    init(id: UUID = UUID(), attractionId: UUID, attractionName: String, visitDate: Date = Date(), duration: TimeInterval? = nil, rating: Int? = nil, notes: String? = nil, photos: [Photo] = [], sharedWithFriends: Bool = false) {
        self.id = id
        self.attractionId = attractionId
        self.attractionName = attractionName
        self.visitDate = visitDate
        self.duration = duration
        self.rating = rating
        self.notes = notes
        self.photos = photos
        self.sharedWithFriends = sharedWithFriends
    }

    var formattedVisitDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: visitDate)
    }

    var formattedDuration: String? {
        guard let duration = duration else { return nil }

        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - API Response Models

/// Response model for heritage site API
struct SiteResponse: Codable {
    let id: Int
    let name: String
    let latitude: Double
    let longitude: Double
    let description: String?
    let history: String?
    let media: [MediaResponse]

    /// Converts API response to Attraction model
    func toAttraction() -> Attraction {
        return Attraction(
            id: UUID(),
            name: name,
            coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            description: description ?? "",
            category: .historical, // Default category for heritage sites
            photos: media.compactMap { $0.toPhoto() },
            audioNarration: media.first(where: { $0.type == "audio" })?.toAudioNarration(),
            popularityScore: 0.8, // Default score
            trendingScore: 0.6, // Default score
            address: "\(name), New York, NY",
            website: nil,
            phoneNumber: nil,
            openingHours: nil,
            priceRange: .free, // Heritage sites are typically free
            tags: ["heritage", "historical", "nyc"],
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}

/// Response model for media API
struct MediaResponse: Codable {
    let id: Int
    let siteId: Int
    let type: String
    let url: String
    let caption: String?

    private enum CodingKeys: String, CodingKey {
        case id
        case siteId = "site_id"
        case type
        case url
        case caption
    }

    /// Converts to Photo model if type is image
    func toPhoto() -> Photo? {
        guard type == "image", let photoURL = URL(string: url) else { return nil }

        return Photo(
            url: photoURL,
            caption: caption,
            photographer: nil,
            createdAt: Date(),
            width: nil,
            height: nil,
            isHero: false
        )
    }

    /// Converts to AudioNarration model if type is audio
    func toAudioNarration() -> AudioNarration? {
        guard type == "audio", let audioURL = URL(string: url) else { return nil }

        return AudioNarration(
            url: audioURL,
            duration: 0, // Duration would need to be fetched separately
            narrator: nil,
            language: "en",
            transcript: caption,
            createdAt: Date()
        )
    }
}

// MARK: - Error Models

/// Custom error types for the application
enum ChillNYCError: LocalizedError {
    case networkError(String)
    case authenticationError(String)
    case locationError(String)
    case dataError(String)
    case unknownError

    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return "Network Error: \(message)"
        case .authenticationError(let message):
            return "Authentication Error: \(message)"
        case .locationError(let message):
            return "Location Error: \(message)"
        case .dataError(let message):
            return "Data Error: \(message)"
        case .unknownError:
            return "An unknown error occurred"
        }
    }
}

/// CloudKit specific errors
enum CloudKitError: LocalizedError {
    case invalidRecord
    case networkUnavailable
    case quotaExceeded
    case authenticationRequired
    case unknownError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidRecord:
            return "Invalid record format"
        case .networkUnavailable:
            return "Network connection unavailable"
        case .quotaExceeded:
            return "iCloud storage quota exceeded"
        case .authenticationRequired:
            return "Please sign in to iCloud"
        case .unknownError(let error):
            return "CloudKit error: \(error.localizedDescription)"
        }
    }
}

// MARK: - Extensions

/// Extension to make PersonNameComponents Codable
extension PersonNameComponents: Codable {
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(namePrefix, forKey: .namePrefix)
        try container.encodeIfPresent(givenName, forKey: .givenName)
        try container.encodeIfPresent(middleName, forKey: .middleName)
        try container.encodeIfPresent(familyName, forKey: .familyName)
        try container.encodeIfPresent(nameSuffix, forKey: .nameSuffix)
        try container.encodeIfPresent(nickname, forKey: .nickname)
    }

    public init(from decoder: Decoder) throws {
        self.init()
        let container = try decoder.container(keyedBy: CodingKeys.self)
        namePrefix = try container.decodeIfPresent(String.self, forKey: .namePrefix)
        givenName = try container.decodeIfPresent(String.self, forKey: .givenName)
        middleName = try container.decodeIfPresent(String.self, forKey: .middleName)
        familyName = try container.decodeIfPresent(String.self, forKey: .familyName)
        nameSuffix = try container.decodeIfPresent(String.self, forKey: .nameSuffix)
        nickname = try container.decodeIfPresent(String.self, forKey: .nickname)
    }

    private enum CodingKeys: String, CodingKey {
        case namePrefix, givenName, middleName, familyName, nameSuffix, nickname
    }
}

// MARK: - Search and Filter Models

/// Search filter options
struct SearchFilters: Codable {
    var categories: [AttractionCategory]
    var priceRanges: [PriceRange]
    var maxDistance: Double? // in meters
    var isOpenNow: Bool
    var hasAudioGuide: Bool
    var isAccessible: Bool
    var minRating: Double?

    init(categories: [AttractionCategory] = [], priceRanges: [PriceRange] = [], maxDistance: Double? = nil, isOpenNow: Bool = false, hasAudioGuide: Bool = false, isAccessible: Bool = false, minRating: Double? = nil) {
        self.categories = categories
        self.priceRanges = priceRanges
        self.maxDistance = maxDistance
        self.isOpenNow = isOpenNow
        self.hasAudioGuide = hasAudioGuide
        self.isAccessible = isAccessible
        self.minRating = minRating
    }

    /// Returns true if no filters are applied
    var isEmpty: Bool {
        return categories.isEmpty &&
               priceRanges.isEmpty &&
               maxDistance == nil &&
               !isOpenNow &&
               !hasAudioGuide &&
               !isAccessible &&
               minRating == nil
    }

    /// Clears all filters
    mutating func clear() {
        categories.removeAll()
        priceRanges.removeAll()
        maxDistance = nil
        isOpenNow = false
        hasAudioGuide = false
        isAccessible = false
        minRating = nil
    }
}

/// Search result with relevance scoring
struct SearchResult: Identifiable {
    let id = UUID()
    let attraction: Attraction
    let relevanceScore: Double
    let matchedFields: [String]

    init(attraction: Attraction, relevanceScore: Double, matchedFields: [String] = []) {
        self.attraction = attraction
        self.relevanceScore = relevanceScore
        self.matchedFields = matchedFields
    }
}

// MARK: - Recommendation Models

/// Recommendation context for AI engine
struct RecommendationContext: Codable {
    let userLocation: CLLocationCoordinate2D?
    let timeOfDay: Date
    let weather: WeatherCondition?
    let groupSize: Int
    let visitDuration: TimeInterval?
    let previousVisits: [UUID] // Attraction IDs
    let currentMood: UserMood?

    init(userLocation: CLLocationCoordinate2D? = nil, timeOfDay: Date = Date(), weather: WeatherCondition? = nil, groupSize: Int = 1, visitDuration: TimeInterval? = nil, previousVisits: [UUID] = [], currentMood: UserMood? = nil) {
        self.userLocation = userLocation
        self.timeOfDay = timeOfDay
        self.weather = weather
        self.groupSize = groupSize
        self.visitDuration = visitDuration
        self.previousVisits = previousVisits
        self.currentMood = currentMood
    }
}

/// Weather conditions for recommendations
enum WeatherCondition: String, CaseIterable, Codable {
    case sunny = "sunny"
    case cloudy = "cloudy"
    case rainy = "rainy"
    case snowy = "snowy"
    case windy = "windy"
    case hot = "hot"
    case cold = "cold"

    var isOutdoorFriendly: Bool {
        switch self {
        case .sunny, .cloudy: return true
        case .rainy, .snowy, .windy, .hot, .cold: return false
        }
    }
}

/// User mood for personalized recommendations
enum UserMood: String, CaseIterable, Codable {
    case adventurous = "adventurous"
    case relaxed = "relaxed"
    case cultural = "cultural"
    case social = "social"
    case educational = "educational"
    case romantic = "romantic"
    case family = "family"

    var preferredCategories: [AttractionCategory] {
        switch self {
        case .adventurous:
            return [.sports, .nature, .entertainment]
        case .relaxed:
            return [.park, .nature, .cultural]
        case .cultural:
            return [.museum, .cultural, .historical, .architecture]
        case .social:
            return [.restaurant, .entertainment, .nightlife]
        case .educational:
            return [.museum, .education, .historical]
        case .romantic:
            return [.park, .restaurant, .cultural, .landmark]
        case .family:
            return [.park, .museum, .entertainment, .education]
        }
    }
}

// MARK: - Analytics Models

/// Analytics event for tracking user behavior
struct AnalyticsEvent: Codable {
    let eventType: EventType
    let attractionId: UUID?
    let userId: String?
    let timestamp: Date
    let properties: [String: String]

    enum EventType: String, Codable {
        case attractionViewed = "attraction_viewed"
        case attractionFavorited = "attraction_favorited"
        case attractionVisited = "attraction_visited"
        case searchPerformed = "search_performed"
        case filterApplied = "filter_applied"
        case recommendationShown = "recommendation_shown"
        case recommendationClicked = "recommendation_clicked"
        case audioStarted = "audio_started"
        case audioCompleted = "audio_completed"
        case photoViewed = "photo_viewed"
        case directionsRequested = "directions_requested"
        case attractionShared = "attraction_shared"
    }

    init(eventType: EventType, attractionId: UUID? = nil, userId: String? = nil, timestamp: Date = Date(), properties: [String: String] = [:]) {
        self.eventType = eventType
        self.attractionId = attractionId
        self.userId = userId
        self.timestamp = timestamp
        self.properties = properties
    }
}
