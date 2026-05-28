import Foundation

enum AppConstants {
    static let appName = "CodexLearn"
    static let appVersion = "1.0.0"
    static let buildNumber = "1"

    enum Limits {
        static let maxTopicTitleLength = 100
        static let minTopicTitleLength = 2
        static let maxDescriptionLength = 500
        static let freeMaxTopics = 1
        static let paidMaxTopics = 3
        static let freeDailyCredits = 1
        static let minPasswordLength = 8
    }

    enum LessonDefaults {
        static let beginnerLessonCount = 8...12
        static let intermediateLessonCount = 10...15
        static let expertLessonCount = 12...18
        static let defaultEstimatedMinutes = 15
    }

    enum Animation {
        static let standardDuration = 0.3
        static let completionDuration = 2.0
    }

    enum UserDefaults {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let lastSelectedTab = "lastSelectedTab"
    }
}
