import Foundation
import AuthenticationServices

@MainActor
class AuthManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isGuest = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let userDefaults = UserDefaults.standard
    private let tokenKey = "auth_token"
    private let guestKey = "is_guest"
    
    init() {
        checkExistingSession()
    }
    
    private func checkExistingSession() {
        if userDefaults.bool(forKey: guestKey) {
            isGuest = true
            isAuthenticated = true
            return
        }
        
        if let token = userDefaults.string(forKey: tokenKey), !token.isEmpty {
            isAuthenticated = true
        }
    }
    
    func signInAsGuest() {
        isLoading = true
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isGuest = true
            self.isAuthenticated = true
            self.userDefaults.set(true, forKey: self.guestKey)
            self.isLoading = false
        }
    }
    
    func signInWithApple(authorization: ASAuthorization) async {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            errorMessage = "Failed to get Apple ID credential"
            return
        }
        
        guard let identityTokenData = appleIDCredential.identityToken,
              let identityToken = String(data: identityTokenData, encoding: .utf8) else {
            errorMessage = "Failed to get identity token"
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        // Simulate successful auth
        let user = User(
            id: appleIDCredential.user,
            email: appleIDCredential.email,
            fullName: [appleIDCredential.fullName?.givenName, appleIDCredential.fullName?.familyName]
                .compactMap { $0 }
                .joined(separator: " ")
        )
        
        userDefaults.set(identityToken, forKey: tokenKey)
        currentUser = user
        isAuthenticated = true
    }
    
    func signOut() {
        userDefaults.removeObject(forKey: tokenKey)
        currentUser = nil
        isAuthenticated = false
    }
}
