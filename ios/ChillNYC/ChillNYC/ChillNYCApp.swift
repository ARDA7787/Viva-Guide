//
//  ChillNYCApp.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import SwiftUI
import CloudKit

@main
struct ChillNYCApp: App {
    @StateObject private var authenticationService = AuthenticationService()
    @StateObject private var locationService = LocationService()
    @StateObject private var recommendationEngine = OpenAIRecommendationEngine()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authenticationService)
                .environmentObject(locationService)
                .environmentObject(recommendationEngine)
                .onAppear {
                    setupApp()
                }
        }
    }
    
    private func setupApp() {
        // Configure CloudKit container
        configureCloudKit()
        
        // Request location permissions
        locationService.requestLocationPermission()
        
        // Initialize recommendation engine
        recommendationEngine.initialize()
    }
    
    private func configureCloudKit() {
        // CloudKit configuration will be implemented here
        // This includes setting up the container and checking account status
    }
}

// MARK: - App Configuration
extension ChillNYCApp {
    static let cloudKitContainer = CKContainer(identifier: "iCloud.com.chillnyc.app")
    static let openAIAPIKey = Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String ?? ""
}
