import Foundation
import SwiftUI
import SwiftData

@Observable
final class AuthViewModel {
    var email = ""
    var password = ""
    var displayName = ""
    var isSignUp = false
    var showError = false
    var errorMessage = ""
    var isLoading = false

    private let authService = AuthService.shared

    var isAuthenticated: Bool {
        authService.isAuthenticated
    }

    var currentUser: User? {
        authService.currentUser
    }

    var isFormValid: Bool {
        let emailValid = email.contains("@") && email.contains(".")
        let passwordValid = password.count >= 8
        if isSignUp {
            return emailValid && passwordValid && !displayName.isEmpty
        }
        return emailValid && passwordValid
    }

    func signIn(modelContext: ModelContext) async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.signIn(
                email: email,
                password: password,
                modelContext: modelContext
            )
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func signUp(modelContext: ModelContext) async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.signUp(
                email: email,
                password: password,
                displayName: displayName,
                modelContext: modelContext
            )
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func signOut() {
        authService.signOut()
    }

    func restoreSession(modelContext: ModelContext) {
        authService.restoreSession(modelContext: modelContext)
    }
}
