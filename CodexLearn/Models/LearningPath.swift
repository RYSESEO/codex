import Foundation
import SwiftData

@Model
final class LearningPath {
    @Attribute(.unique) var id: UUID
    var difficulty: PathDifficulty
    var title: String
    var pathDescription: String
    var estimatedHours: Double
    var isLocked: Bool
    var createdAt: Date

    var topic: Topic?

    @Relationship(deleteRule: .cascade, inverse: \Lesson.learningPath)
    var lessons: [Lesson]

    var sortedLessons: [Lesson] {
        lessons.sorted { $0.orderIndex < $1.orderIndex }
    }

    var completedLessonCount: Int {
        lessons.filter { $0.isCompleted }.count
    }

    var completionPercentage: Double {
        guard !lessons.isEmpty else { return 0 }
        return Double(completedLessonCount) / Double(lessons.count) * 100
    }

    var isCompleted: Bool {
        !lessons.isEmpty && lessons.allSatisfy { $0.isCompleted }
    }

    var nextLesson: Lesson? {
        sortedLessons.first { !$0.isCompleted }
    }

    init(
        id: UUID = UUID(),
        difficulty: PathDifficulty,
        title: String,
        pathDescription: String,
        estimatedHours: Double,
        isLocked: Bool = false
    ) {
        self.id = id
        self.difficulty = difficulty
        self.title = title
        self.pathDescription = pathDescription
        self.estimatedHours = estimatedHours
        self.isLocked = isLocked
        self.createdAt = Date()
        self.lessons = []
    }
}

enum PathDifficulty: String, Codable, CaseIterable, Comparable {
    case beginner
    case intermediate
    case expert

    var displayName: String {
        rawValue.capitalized
    }

    var iconName: String {
        switch self {
        case .beginner: return "star"
        case .intermediate: return "star.leadinghalf.filled"
        case .expert: return "star.fill"
        }
    }

    var color: String {
        switch self {
        case .beginner: return "green"
        case .intermediate: return "orange"
        case .expert: return "red"
        }
    }

    private var sortOrder: Int {
        switch self {
        case .beginner: return 0
        case .intermediate: return 1
        case .expert: return 2
        }
    }

    static func < (lhs: PathDifficulty, rhs: PathDifficulty) -> Bool {
        lhs.sortOrder < rhs.sortOrder
    }
}
