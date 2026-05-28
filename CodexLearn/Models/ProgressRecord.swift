import Foundation
import SwiftData

@Model
final class ProgressRecord {
    @Attribute(.unique) var id: UUID
    var topicID: UUID
    var pathDifficulty: PathDifficulty
    var lessonID: UUID
    var completedAt: Date
    var timeSpentMinutes: Int
    var quizScore: Double?

    var user: User?

    init(
        id: UUID = UUID(),
        topicID: UUID,
        pathDifficulty: PathDifficulty,
        lessonID: UUID,
        timeSpentMinutes: Int,
        quizScore: Double? = nil
    ) {
        self.id = id
        self.topicID = topicID
        self.pathDifficulty = pathDifficulty
        self.lessonID = lessonID
        self.completedAt = Date()
        self.timeSpentMinutes = timeSpentMinutes
        self.quizScore = quizScore
    }
}
