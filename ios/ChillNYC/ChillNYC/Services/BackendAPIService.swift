//
//  BackendAPIService.swift
//  ChillNYC
//
//  Created by Augment Agent on 2025-08-08.
//

import Foundation
import CoreLocation

final class BackendAPIService {
    static let shared = BackendAPIService()
    private let baseURL: URL
    private let session: URLSession

    private init(session: URLSession = .shared) {
        // Read from Info.plist (e.g., http://127.0.0.1:8000)
        let urlString = Bundle.main.object(forInfoDictionaryKey: "BACKEND_BASE_URL") as? String ?? "http://127.0.0.1:8000"
        self.baseURL = URL(string: urlString) ?? URL(string: "http://127.0.0.1:8000")!
        self.session = session
    }

    struct APIError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    // Fetch sites from backend and map to domain Attraction models
    func fetchNearbyAttractions(latitude: Double?, longitude: Double?, radiusKilometers: Double?) async throws -> [Attraction] {
        var components = URLComponents(url: baseURL.appendingPathComponent("/api/sites"), resolvingAgainstBaseURL: false)
        var items: [URLQueryItem] = []
        if let latitude { items.append(URLQueryItem(name: "lat", value: String(latitude))) }
        if let longitude { items.append(URLQueryItem(name: "lon", value: String(longitude))) }
        if let radiusKilometers { items.append(URLQueryItem(name: "radius", value: String(radiusKilometers))) }
        if !items.isEmpty { components?.queryItems = items }

        guard let url = components?.url else { throw APIError(message: "Invalid URL") }

        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            throw APIError(message: "Server returned status code \(http.statusCode)")
        }

        let decoder = JSONDecoder()
        // Backend returns an array of Site-like objects; decode to SiteResponse
        let siteResponses = try decoder.decode([SiteResponse].self, from: data)
        return siteResponses.map { $0.toAttraction() }
    }
}

