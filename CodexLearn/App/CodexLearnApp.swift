import SwiftUI
import SwiftData

@main
struct CodexLearnApp: App {
    @State private var authViewModel = AuthViewModel()
    @State private var subscriptionService = SubscriptionService.shared

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            User.self,
            Topic.self,
            LearningPath.self,
            Lesson.self,
            QuizQuestion.self,
            Certificate.self,
            ProgressRecord.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView(authViewModel: authViewModel)
                .task {
                    await subscriptionService.updateSubscriptionStatus()
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
