import Foundation
import SwiftData

@Model
final class Lesson {
    @Attribute(.unique) var id: UUID
    var title: String
    var lessonDescription: String
    var content: String
    var orderIndex: Int
    var estimatedMinutes: Int
    var isCompleted: Bool
    var completedAt: Date?
    var lessonType: LessonType
    var createdAt: Date

    var learningPath: LearningPath?

    @Relationship(deleteRule: .cascade, inverse: \QuizQuestion.lesson)
    var quizQuestions: [QuizQuestion]

    var hasQuiz: Bool {
        !quizQuestions.isEmpty
    }

    var sortedQuizQuestions: [QuizQuestion] {
        quizQuestions.sorted { $0.orderIndex < $1.orderIndex }
    }

    init(
        id: UUID = UUID(),
        title: String,
        lessonDescription: String,
        content: String,
        orderIndex: Int,
        estimatedMinutes: Int = 15,
        lessonType: LessonType = .reading
    ) {
        self.id = id
        self.title = title
        self.lessonDescription = lessonDescription
        self.content = content
        self.orderIndex = orderIndex
        self.estimatedMinutes = estimatedMinutes
        self.isCompleted = false
        self.completedAt = nil
        self.lessonType = lessonType
        self.createdAt = Date()
        self.quizQuestions = []
    }
}

enum LessonType: String, Codable, CaseIterable {
    case reading
    case interactive
    case video
    case quiz
    case project

    var iconName: String {
        switch self {
        case .reading: return "doc.text"
        case .interactive: return "hand.tap"
        case .video: return "play.rectangle"
        case .quiz: return "questionmark.circle"
        case .project: return "hammer"
        }
    }

    var displayName: String {
        rawValue.capitalized
    }
}
