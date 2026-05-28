import Foundation

enum SubscriptionTier: String, Codable, CaseIterable {
    case free
    case pro
    case premium

    var displayName: String {
        switch self {
        case .free: return "Free"
        case .pro: return "Pro"
        case .premium: return "Premium"
        }
    }

    var maxConcurrentTopics: Int {
        switch self {
        case .free: return 1
        case .pro, .premium: return 3
        }
    }

    var hasFullPathAccess: Bool {
        self != .free
    }

    var dailyCredits: Int {
        switch self {
        case .free: return 1
        case .pro: return .max
        case .premium: return .max
        }
    }

    var monthlyPrice: String {
        switch self {
        case .free: return "Free"
        case .pro: return "$9.99/mo"
        case .premium: return "$19.99/mo"
        }
    }

    var features: [String] {
        switch self {
        case .free:
            return [
                "1 active topic",
                "Beginner path always unlocked",
                "1 intermediate/expert credit per day",
                "Basic progress tracking"
            ]
        case .pro:
            return [
                "3 concurrent active topics",
                "All paths unlocked",
                "Unlimited access",
                "Digital certificates",
                "Progress analytics"
            ]
        case .premium:
            return [
                "Everything in Pro",
                "3 concurrent active topics",
                "Priority AI generation",
                "Offline access",
                "Certificate sharing",
                "Custom learning pace"
            ]
        }
    }
}

struct SubscriptionStatus {
    let tier: SubscriptionTier
    let isActive: Bool
    let expiresAt: Date?
    let autoRenewing: Bool

    static let free = SubscriptionStatus(
        tier: .free,
        isActive: true,
        expiresAt: nil,
        autoRenewing: false
    )
}
