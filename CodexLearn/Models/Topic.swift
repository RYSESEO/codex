import Foundation
import SwiftData

@Model
final class Topic {
    @Attribute(.unique) var id: UUID
    var title: String
    var topicDescription: String
    var iconName: String
    var status: TopicStatus
    var createdAt: Date
    var updatedAt: Date

    var owner: User?

    @Relationship(deleteRule: .cascade, inverse: \LearningPath.topic)
    var learningPaths: [LearningPath]

    var beginnerPath: LearningPath? {
        learningPaths.first { $0.difficulty == .beginner }
    }

    var intermediatePath: LearningPath? {
        learningPaths.first { $0.difficulty == .intermediate }
    }

    var expertPath: LearningPath? {
        learningPaths.first { $0.difficulty == .expert }
    }

    var overallProgress: Double {
        guard !learningPaths.isEmpty else { return 0 }
        let total = learningPaths.reduce(0.0) { $0 + $1.completionPercentage }
        return total / Double(learningPaths.count)
    }

    var isFullyCompleted: Bool {
        learningPaths.count == 3 && learningPaths.allSatisfy { $0.isCompleted }
    }

    init(
        id: UUID = UUID(),
        title: String,
        topicDescription: String,
        iconName: String = "book.fill"
    ) {
        self.id = id
        self.title = title
        self.topicDescription = topicDescription
        self.iconName = iconName
        self.status = .generating
        self.createdAt = Date()
        self.updatedAt = Date()
        self.learningPaths = []
    }
}

enum TopicStatus: String, Codable, CaseIterable {
    case generating
    case active
    case completed
    case archived
}
