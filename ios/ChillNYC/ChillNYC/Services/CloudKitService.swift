//
//  CloudKitService.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import Foundation
import CloudKit
import Combine

/// Service responsible for CloudKit operations including user data sync and storage
class CloudKitService: ObservableObject {
    // MARK: - Properties
    private let container: CKContainer
    private let privateDatabase: CKDatabase
    private let publicDatabase: CKDatabase
    
    // MARK: - Initialization
    init() {
        self.container = CKContainer(identifier: "iCloud.com.chillnyc.app")
        self.privateDatabase = container.privateCloudDatabase
        self.publicDatabase = container.publicCloudDatabase
    }
    
    // MARK: - User Management
    
    /// Saves user data to CloudKit
    /// - Parameter user: User object to save
    func saveUser(_ user: User) async throws {
        let record = CKRecord(recordType: "User", recordID: CKRecord.ID(recordName: user.id))
        
        record["appleID"] = user.appleID
        record["email"] = user.email
        record["createdAt"] = user.createdAt
        record["lastActiveAt"] = user.lastActiveAt
        
        // Encode complex objects as Data
        if let preferencesData = try? JSONEncoder().encode(user.preferences) {
            record["preferences"] = preferencesData
        }
        
        if let visitHistoryData = try? JSONEncoder().encode(user.visitHistory) {
            record["visitHistory"] = visitHistoryData
        }
        
        if let favoriteCategoriesData = try? JSONEncoder().encode(user.favoriteCategories) {
            record["favoriteCategories"] = favoriteCategoriesData
        }
        
        _ = try await privateDatabase.save(record)
    }
    
    /// Fetches user data from CloudKit
    /// - Parameter id: User ID to fetch
    /// - Returns: User object
    func fetchUser(id: String) async throws -> User {
        let recordID = CKRecord.ID(recordName: id)
        let record = try await privateDatabase.record(for: recordID)
        
        guard let appleID = record["appleID"] as? String,
              let createdAt = record["createdAt"] as? Date,
              let lastActiveAt = record["lastActiveAt"] as? Date else {
            throw CloudKitError.invalidRecord
        }
        
        // Decode complex objects
        var preferences = UserPreferences()
        if let preferencesData = record["preferences"] as? Data {
            preferences = (try? JSONDecoder().decode(UserPreferences.self, from: preferencesData)) ?? UserPreferences()
        }
        
        var visitHistory: [VisitRecord] = []
        if let visitHistoryData = record["visitHistory"] as? Data {
            visitHistory = (try? JSONDecoder().decode([VisitRecord].self, from: visitHistoryData)) ?? []
        }
        
        var favoriteCategories: [AttractionCategory] = []
        if let favoriteCategoriesData = record["favoriteCategories"] as? Data {
            favoriteCategories = (try? JSONDecoder().decode([AttractionCategory].self, from: favoriteCategoriesData)) ?? []
        }
        
        return User(
            id: id,
            appleID: appleID,
            fullName: nil, // PersonNameComponents not stored in CloudKit for privacy
            email: record["email"] as? String,
            preferences: preferences,
            visitHistory: visitHistory,
            favoriteCategories: favoriteCategories,
            createdAt: createdAt,
            lastActiveAt: lastActiveAt
        )
    }
    
    /// Clears all user data from local cache
    func clearUserData() {
        // Clear any local caches
        // This is called during sign out
    }
    
    // MARK: - Account Status
    
    /// Checks CloudKit account status
    /// - Returns: Account status
    func checkAccountStatus() async throws -> CKAccountStatus {
        return try await container.accountStatus()
    }
    
    /// Requests application permission for CloudKit
    /// - Parameter permission: Permission to request
    /// - Returns: Permission status
    func requestApplicationPermission(_ permission: CKContainer.ApplicationPermissions) async throws -> CKContainer.ApplicationPermissionStatus {
        return try await container.requestApplicationPermission(permission)
    }
}

// MARK: - Error Handling
extension CloudKitService {
    /// Handles CloudKit errors and provides user-friendly messages
    /// - Parameter error: CloudKit error
    /// - Returns: User-friendly error message
    func handleCloudKitError(_ error: Error) -> String {
        guard let ckError = error as? CKError else {
            return "An unknown error occurred"
        }
        
        switch ckError.code {
        case .notAuthenticated:
            return "Please sign in to iCloud to sync your data"
        case .networkUnavailable, .networkFailure:
            return "Network connection unavailable. Please try again later"
        case .quotaExceeded:
            return "iCloud storage quota exceeded"
        case .requestRateLimited:
            return "Too many requests. Please try again later"
        case .serviceUnavailable:
            return "iCloud service is temporarily unavailable"
        default:
            return "iCloud sync error: \(ckError.localizedDescription)"
        }
    }
}
