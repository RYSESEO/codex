import Foundation
import SwiftData

@Model
final class QuizQuestion {
    @Attribute(.unique) var id: UUID
    var question: String
    var options: [String]
    var correctAnswerIndex: Int
    var explanation: String
    var orderIndex: Int
    var userAnswerIndex: Int?

    var lesson: Lesson?

    var isAnswered: Bool {
        userAnswerIndex != nil
    }

    var isCorrect: Bool {
        userAnswerIndex == correctAnswerIndex
    }

    init(
        id: UUID = UUID(),
        question: String,
        options: [String],
        correctAnswerIndex: Int,
        explanation: String,
        orderIndex: Int
    ) {
        self.id = id
        self.question = question
        self.options = options
        self.correctAnswerIndex = correctAnswerIndex
        self.explanation = explanation
        self.orderIndex = orderIndex
        self.userAnswerIndex = nil
    }
}
