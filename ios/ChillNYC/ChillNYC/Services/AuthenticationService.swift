//
//  AuthenticationService.swift
//  ChillNYC
//
//  Created by Chill NYC Team on 8/6/25.
//

import Foundation
import AuthenticationServices
import CloudKit
import Combine

@MainActor
class AuthenticationService: NSObject, ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var authenticationState: AuthenticationState = .unauthenticated

    private var cancellables = Set<AnyCancellable>()
    private let cloudKitService = CloudKitService()
    
    enum AuthenticationState {
        case unauthenticated
        case authenticating
        case authenticated
        case error(String)
    }
    
    override init() {
        super.init()
        checkAuthenticationState()
    }
    
    // MARK: - Public Methods
    
    func signInWithApple() {
        authenticationState = .authenticating
        
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        authenticationState = .unauthenticated
        
        // Clear user data from CloudKit cache
        cloudKitService.clearUserData()
        
        // Clear local storage
        UserDefaults.standard.removeObject(forKey: "user_id")
        UserDefaults.standard.removeObject(forKey: "apple_user_id")
    }
    
    // MARK: - Private Methods
    
    private func checkAuthenticationState() {
        // Check if user was previously authenticated
        if let userId = UserDefaults.standard.string(forKey: "user_id"),
           let appleUserId = UserDefaults.standard.string(forKey: "apple_user_id") {
            
            // Verify Apple ID credential is still valid
            let provider = ASAuthorizationAppleIDProvider()
            provider.getCredentialState(forUserID: appleUserId) { [weak self] credentialState, error in
                DispatchQueue.main.async {
                    switch credentialState {
                    case .authorized:
                        self?.loadUserProfile(userId: userId)
                    case .revoked, .notFound:
                        self?.signOut()
                    case .transferred:
                        // Handle user migration if needed
                        self?.handleUserTransfer(userId: userId)
                    @unknown default:
                        self?.signOut()
                    }
                }
            }
        }
    }
    
    private func loadUserProfile(userId: String) {
        Task {
            do {
                let user = try await cloudKitService.fetchUser(id: userId)
                await MainActor.run {
                    self.currentUser = user
                    self.isAuthenticated = true
                    self.authenticationState = .authenticated
                }
            } catch {
                await MainActor.run {
                    self.authenticationState = .error("Failed to load user profile: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func handleUserTransfer(userId: String) {
        // Handle Apple ID transfer scenario
        // This is rare but can happen when users transfer devices
        signOut()
    }
    
    private func createUserProfile(appleUserID: String, fullName: PersonNameComponents?, email: String?) async throws -> User {
        let user = User(
            id: UUID().uuidString,
            appleID: appleUserID,
            fullName: fullName,
            email: email,
            preferences: UserPreferences(),
            visitHistory: [],
            favoriteCategories: [],
            createdAt: Date(),
            lastActiveAt: Date()
        )
        
        // Save to CloudKit
        try await cloudKitService.saveUser(user)
        
        // Save to local storage
        UserDefaults.standard.set(user.id, forKey: "user_id")
        UserDefaults.standard.set(appleUserID, forKey: "apple_user_id")
        
        return user
    }
}

// MARK: - ASAuthorizationControllerDelegate
extension AuthenticationService: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        Task {
            do {
                if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
                    let user = try await createUserProfile(
                        appleUserID: appleIDCredential.user,
                        fullName: appleIDCredential.fullName,
                        email: appleIDCredential.email
                    )
                    
                    await MainActor.run {
                        self.currentUser = user
                        self.isAuthenticated = true
                        self.authenticationState = .authenticated
                    }
                }
            } catch {
                await MainActor.run {
                    self.authenticationState = .error("Authentication failed: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        DispatchQueue.main.async {
            if let authError = error as? ASAuthorizationError {
                switch authError.code {
                case .canceled:
                    self.authenticationState = .unauthenticated
                case .failed:
                    self.authenticationState = .error("Authentication failed")
                case .invalidResponse:
                    self.authenticationState = .error("Invalid response from Apple")
                case .notHandled:
                    self.authenticationState = .error("Authentication not handled")
                case .unknown:
                    self.authenticationState = .error("Unknown authentication error")
                @unknown default:
                    self.authenticationState = .error("Unexpected authentication error")
                }
            } else {
                self.authenticationState = .error("Authentication error: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - ASAuthorizationControllerPresentationContextProviding
extension AuthenticationService: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            fatalError("No window available for authentication presentation")
        }
        return window
    }
}
