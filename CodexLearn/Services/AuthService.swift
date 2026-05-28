import Foundation
import SwiftData
import AuthenticationServices

/// Handles user authentication and session management.
final class AuthService: ObservableObject {

    static let shared = AuthService()

    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var authError: AuthError?

    private let keychainKey = "com.codexlearn.auth.token"

    private init() {}

    // MARK: - Sign In with Apple

    func handleSignInWithApple(result: Result<ASAuthorization, Error>, modelContext: ModelContext) {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                authError = .invalidCredential
                return
            }
            processAppleCredential(credential, modelContext: modelContext)
        case .failure(let error):
            authError = .signInFailed(error.localizedDescription)
        }
    }

    private func processAppleCredential(_ credential: ASAuthorizationAppleIDCredential, modelContext: ModelContext) {
        let userID = credential.user
        let email = credential.email ?? "\(userID)@privaterelay.appleid.com"
        let fullName = [credential.fullName?.givenName, credential.fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")
        let displayName = fullName.isEmpty ? "Learner" : fullName

        let fetchDescriptor = FetchDescriptor<User>(
            predicate: #Predicate { $0.email == email }
        )

        if let existingUser = try? modelContext.fetch(fetchDescriptor).first {
            existingUser.lastActiveAt = Date()
            currentUser = existingUser
        } else {
            let newUser = User(email: email, displayName: displayName)
            modelContext.insert(newUser)
            currentUser = newUser
        }

        try? modelContext.save()
        isAuthenticated = true
        saveToken(userID)
    }

    // MARK: - Email/Password Auth

    func signIn(email: String, password: String, modelContext: ModelContext) async throws {
        isLoading = true
        defer { isLoading = false }

        // Simulated authentication — replace with real backend call
        try await Task.sleep(nanoseconds: 1_000_000_000)

        let fetchDescriptor = FetchDescriptor<User>(
            predicate: #Predicate { $0.email == email }
        )

        if let existingUser = try? modelContext.fetch(fetchDescriptor).first {
            existingUser.lastActiveAt = Date()
            currentUser = existingUser
        } else {
            let newUser = User(email: email, displayName: email.components(separatedBy: "@").first ?? "Learner")
            modelContext.insert(newUser)
            currentUser = newUser
        }

        try? modelContext.save()
        isAuthenticated = true
        saveToken(email)
    }

    func signUp(email: String, password: String, displayName: String, modelContext: ModelContext) async throws {
        isLoading = true
        defer { isLoading = false }

        let fetchDescriptor = FetchDescriptor<User>(
            predicate: #Predicate { $0.email == email }
        )

        if let _ = try? modelContext.fetch(fetchDescriptor).first {
            throw AuthError.emailAlreadyInUse
        }

        let newUser = User(email: email, displayName: displayName)
        modelContext.insert(newUser)
        try? modelContext.save()

        currentUser = newUser
        isAuthenticated = true
        saveToken(email)
    }

    // MARK: - Session Management

    func signOut() {
        currentUser = nil
        isAuthenticated = false
        removeToken()
    }

    func restoreSession(modelContext: ModelContext) {
        guard let token = loadToken() else { return }

        let fetchDescriptor = FetchDescriptor<User>(
            predicate: #Predicate { $0.email == token }
        )

        if let user = try? modelContext.fetch(fetchDescriptor).first {
            currentUser = user
            isAuthenticated = true
            user.lastActiveAt = Date()
            try? modelContext.save()
        }
    }

    // MARK: - Keychain Helpers

    private func saveToken(_ token: String) {
        let data = Data(token.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainKey,
            kSecValueData as String: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    private func loadToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func removeToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainKey
        ]
        SecItemDelete(query as CFDictionary)
    }
}

enum AuthError: LocalizedError {
    case invalidCredential
    case signInFailed(String)
    case emailAlreadyInUse
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidCredential: return "Invalid credentials provided."
        case .signInFailed(let msg): return "Sign in failed: \(msg)"
        case .emailAlreadyInUse: return "An account with this email already exists."
        case .networkError: return "Network error. Please try again."
        }
    }
}
