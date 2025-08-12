//
//  OpenAIClient.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import Foundation

/// Client for interacting with OpenAI API for recommendation generation
class OpenAIClient {
    // MARK: - Properties
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1"
    private let session = URLSession.shared
    
    // MARK: - Types
    enum Model: String {
        case gpt35Turbo = "gpt-3.5-turbo"
        case gpt4 = "gpt-4"
        case gpt4Turbo = "gpt-4-turbo-preview"
    }
    
    enum OpenAIError: Error, LocalizedError {
        case invalidAPIKey
        case networkError(String)
        case decodingError
        case rateLimitExceeded
        case invalidRequest
        
        var errorDescription: String? {
            switch self {
            case .invalidAPIKey:
                return "Invalid OpenAI API key"
            case .networkError(let message):
                return "Network error: \(message)"
            case .decodingError:
                return "Failed to decode response"
            case .rateLimitExceeded:
                return "Rate limit exceeded. Please try again later"
            case .invalidRequest:
                return "Invalid request format"
            }
        }
    }
    
    // MARK: - Initialization
    init() {
        // Get API key from Info.plist or environment
        self.apiKey = Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String ?? ""
        
        if apiKey.isEmpty {
            print("⚠️ Warning: OpenAI API key not found. Set OPENAI_API_KEY in Info.plist")
        }
    }
    
    // MARK: - Public Methods
    
    /// Generates a completion using OpenAI's chat API
    /// - Parameters:
    ///   - prompt: The prompt to send to the AI
    ///   - model: The model to use
    ///   - maxTokens: Maximum tokens in response
    ///   - temperature: Creativity level (0.0 - 1.0)
    /// - Returns: AI response text
    func getCompletion(
        prompt: String,
        model: Model = .gpt35Turbo,
        maxTokens: Int = 500,
        temperature: Double = 0.7
    ) async throws -> String {
        
        guard !apiKey.isEmpty else {
            throw OpenAIError.invalidAPIKey
        }
        
        let request = ChatCompletionRequest(
            model: model.rawValue,
            messages: [
                ChatMessage(role: "user", content: prompt)
            ],
            maxTokens: maxTokens,
            temperature: temperature
        )
        
        let url = URL(string: "\(baseURL)/chat/completions")!
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw OpenAIError.invalidRequest
        }
        
        do {
            let (data, response) = try await session.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw OpenAIError.networkError("Invalid response")
            }
            
            switch httpResponse.statusCode {
            case 200:
                let completionResponse = try JSONDecoder().decode(ChatCompletionResponse.self, from: data)
                return completionResponse.choices.first?.message.content ?? ""
                
            case 401:
                throw OpenAIError.invalidAPIKey
                
            case 429:
                throw OpenAIError.rateLimitExceeded
                
            default:
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw OpenAIError.networkError("HTTP \(httpResponse.statusCode): \(errorMessage)")
            }
            
        } catch let error as OpenAIError {
            throw error
        } catch {
            throw OpenAIError.networkError(error.localizedDescription)
        }
    }
    
    /// Generates personalized attraction recommendations
    /// - Parameters:
    ///   - attractions: Available attractions to rank
    ///   - userProfile: User's preferences and history
    ///   - context: Current context (location, time, etc.)
    /// - Returns: Dictionary of attraction names to relevance scores
    func generatePersonalizedRanking(
        attractions: [Attraction],
        userProfile: User,
        context: RecommendationContext
    ) async throws -> [String: Double] {
        
        let prompt = buildRecommendationPrompt(
            attractions: attractions,
            userProfile: userProfile,
            context: context
        )
        
        let response = try await getCompletion(
            prompt: prompt,
            model: .gpt4,
            maxTokens: 1000,
            temperature: 0.3 // Lower temperature for more consistent results
        )
        
        return parseRankingResponse(response)
    }
    
    // MARK: - Private Methods
    
    private func buildRecommendationPrompt(
        attractions: [Attraction],
        userProfile: User,
        context: RecommendationContext
    ) -> String {
        
        let userPreferences = userProfile.preferences.preferredCategories
            .map(\.displayName)
            .joined(separator: ", ")
        
        let pricePreferences = userProfile.preferences.preferredPriceRange
            .map(\.displayName)
            .joined(separator: ", ")
        
        let attractionList = attractions.map { attraction in
            "\(attraction.name): \(attraction.description) (Category: \(attraction.category.displayName), Price: \(attraction.priceRange.displayName))"
        }.joined(separator: "\n")
        
        return """
        You are an AI travel assistant specializing in NYC recommendations. Based on the user's profile and current context, rank these attractions by relevance.
        
        User Profile:
        - Preferred Categories: \(userPreferences.isEmpty ? "No specific preferences" : userPreferences)
        - Price Range: \(pricePreferences.isEmpty ? "Any" : pricePreferences)
        - Previous Visits: \(userProfile.visitHistory.count) attractions visited
        
        Current Context:
        - Time: \(context.timeOfDay)
        - Weather: \(context.weather ?? "Unknown")
        - Location: \(context.locationDescription)
        
        Available Attractions:
        \(attractionList)
        
        Please respond with ONLY a valid JSON object where keys are attraction names and values are relevance scores from 0.0 to 1.0:
        {"attraction_name": 0.85, "another_attraction": 0.72}
        """
    }
    
    private func parseRankingResponse(_ response: String) -> [String: Double] {
        // Clean the response to extract JSON
        let cleanedResponse = response
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let data = cleanedResponse.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            print("Failed to parse OpenAI ranking response: \(response)")
            return [:]
        }
        
        var rankings: [String: Double] = [:]
        for (key, value) in json {
            if let doubleValue = value as? Double {
                rankings[key] = doubleValue
            } else if let intValue = value as? Int {
                rankings[key] = Double(intValue)
            } else if let stringValue = value as? String, let doubleValue = Double(stringValue) {
                rankings[key] = doubleValue
            }
        }
        
        return rankings
    }
}

// MARK: - Request/Response Models

private struct ChatCompletionRequest: Codable {
    let model: String
    let messages: [ChatMessage]
    let maxTokens: Int
    let temperature: Double
    
    enum CodingKeys: String, CodingKey {
        case model, messages, temperature
        case maxTokens = "max_tokens"
    }
}

private struct ChatMessage: Codable {
    let role: String
    let content: String
}

private struct ChatCompletionResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: ChatMessage
    }
}

// MARK: - Supporting Types

struct RecommendationContext {
    let timeOfDay: String
    let weather: String?
    let locationDescription: String
    let companionType: String?
    
    init(timeOfDay: String = "Unknown", weather: String? = nil, locationDescription: String = "NYC", companionType: String? = nil) {
        self.timeOfDay = timeOfDay
        self.weather = weather
        self.locationDescription = locationDescription
        self.companionType = companionType
    }
}
