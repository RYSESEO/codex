import SwiftUI
import SwiftData

struct ContentView: View {
    @Bindable var authViewModel: AuthViewModel
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            } else if !authViewModel.isAuthenticated {
                LoginView(viewModel: authViewModel)
            } else if let user = authViewModel.currentUser {
                MainTabView(user: user, authVM: authViewModel)
            } else {
                ProgressView("Loading...")
            }
        }
        .onAppear {
            authViewModel.restoreSession(modelContext: modelContext)
        }
    }
}
