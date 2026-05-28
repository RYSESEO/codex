import Testing
import SwiftData
@testable import CodexLearn

@Suite("User Model Tests")
struct UserModelTests {

    @Test("New user starts with free tier")
    func newUserDefaultsToFree() {
        let user = User(email: "test@example.com", displayName: "Test User")
        #expect(user.subscriptionTier == .free)
        #expect(user.maxConcurrentTopics == 1)
        #expect(user.canAddTopic == true)
    }

    @Test("Free user has daily credit available initially")
    func freeUserHasDailyCredit() {
        let user = User(email: "test@example.com", displayName: "Test User")
        #expect(user.hasDailyCreditAvailable == true)
    }
}

@Suite("Topic Model Tests")
struct TopicModelTests {

    @Test("New topic starts in generating status")
    func newTopicStatus() {
        let topic = Topic(title: "Swift", topicDescription: "Learn Swift programming")
        #expect(topic.status == .generating)
        #expect(topic.overallProgress == 0)
        #expect(topic.isFullyCompleted == false)
    }
}

@Suite("LearningPath Model Tests")
struct LearningPathModelTests {

    @Test("Path difficulty ordering is correct")
    func difficultyOrdering() {
        #expect(PathDifficulty.beginner < PathDifficulty.intermediate)
        #expect(PathDifficulty.intermediate < PathDifficulty.expert)
    }

    @Test("Empty path has zero completion")
    func emptyPathCompletion() {
        let path = LearningPath(
            difficulty: .beginner,
            title: "Test Path",
            pathDescription: "Test",
            estimatedHours: 5.0
        )
        #expect(path.completionPercentage == 0)
        #expect(path.isCompleted == false)
    }
}

@Suite("Subscription Tests")
struct SubscriptionTests {

    @Test("Free tier has limited features")
    func freeTierLimits() {
        let tier = SubscriptionTier.free
        #expect(tier.maxConcurrentTopics == 1)
        #expect(tier.hasFullPathAccess == false)
        #expect(tier.dailyCredits == 1)
    }

    @Test("Pro tier has full features")
    func proTierFeatures() {
        let tier = SubscriptionTier.pro
        #expect(tier.maxConcurrentTopics == 3)
        #expect(tier.hasFullPathAccess == true)
    }

    @Test("Premium tier has full features")
    func premiumTierFeatures() {
        let tier = SubscriptionTier.premium
        #expect(tier.maxConcurrentTopics == 3)
        #expect(tier.hasFullPathAccess == true)
    }
}

@Suite("Certificate Tests")
struct CertificateTests {

    @Test("Certificate number format is correct")
    func certificateNumberFormat() {
        let cert = Certificate(
            topicTitle: "Swift",
            beginnerCompletedAt: Date(),
            intermediateCompletedAt: Date(),
            expertCompletedAt: Date(),
            totalHoursSpent: 20.0,
            lessonsCompleted: 35
        )
        #expect(cert.formattedCertificateNumber.hasPrefix("CX-"))
        #expect(cert.formattedCertificateNumber.count == 11) // CX- + 8 chars
    }
}
