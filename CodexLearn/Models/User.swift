import Foundation
import SwiftData

@Model
final class User {
    @Attribute(.unique) var id: UUID
    var email: String
    var displayName: String
    var avatarURL: String?
    var subscriptionTier: SubscriptionTier
    var createdAt: Date
    var lastActiveAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Topic.owner)
    var topics: [Topic]

    @Relationship(deleteRule: .cascade, inverse: \Certificate.owner)
    var certificates: [Certificate]

    @Relationship(deleteRule: .cascade, inverse: \ProgressRecord.user)
    var progressRecords: [ProgressRecord]

    var dailyCreditLastUsed: Date?
    var dailyCreditUsedCount: Int

    var activeTopicCount: Int {
        topics.filter { $0.status == .active }.count
    }

    var maxConcurrentTopics: Int {
        switch subscriptionTier {
        case .free: return 1
        case .pro, .premium: return 3
        }
    }

    var canAddTopic: Bool {
        activeTopicCount < maxConcurrentTopics
    }

    var hasDailyCreditAvailable: Bool {
        guard subscriptionTier == .free else { return true }
        guard let lastUsed = dailyCreditLastUsed else { return true }
        return !Calendar.current.isDateInToday(lastUsed) || dailyCreditUsedCount < 1
    }

    init(
        id: UUID = UUID(),
        email: String,
        displayName: String,
        avatarURL: String? = nil,
        subscriptionTier: SubscriptionTier = .free
    ) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.avatarURL = avatarURL
        self.subscriptionTier = subscriptionTier
        self.createdAt = Date()
        self.lastActiveAt = Date()
        self.topics = []
        self.certificates = []
        self.progressRecords = []
        self.dailyCreditLastUsed = nil
        self.dailyCreditUsedCount = 0
    }
}
