import Foundation
import SwiftData

/// Tracks user progress across topics, paths, and lessons.
/// Ensures users don't repeat completed lessons or paths.
final class ProgressService: ObservableObject {

    static let shared = ProgressService()

    private init() {}

    // MARK: - Lesson Completion

    func completeLesson(
        _ lesson: Lesson,
        for user: User,
        timeSpentMinutes: Int,
        quizScore: Double? = nil,
        modelContext: ModelContext
    ) {
        guard !lesson.isCompleted else { return }

        lesson.isCompleted = true
        lesson.completedAt = Date()

        guard let path = lesson.learningPath, let topic = path.topic else { return }

        let record = ProgressRecord(
            topicID: topic.id,
            pathDifficulty: path.difficulty,
            lessonID: lesson.id,
            timeSpentMinutes: timeSpentMinutes,
            quizScore: quizScore
        )
        record.user = user
        modelContext.insert(record)

        if path.isCompleted {
            handlePathCompletion(path, for: user, modelContext: modelContext)
        }

        try? modelContext.save()
    }

    // MARK: - Path Completion

    private func handlePathCompletion(
        _ path: LearningPath,
        for user: User,
        modelContext: ModelContext
    ) {
        guard let topic = path.topic else { return }

        if topic.isFullyCompleted {
            issueCertificate(for: topic, user: user, modelContext: modelContext)
            topic.status = .completed
        } else {
            unlockNextPath(after: path, in: topic)
        }
    }

    private func unlockNextPath(after completedPath: LearningPath, in topic: Topic) {
        switch completedPath.difficulty {
        case .beginner:
            topic.intermediatePath?.isLocked = false
        case .intermediate:
            topic.expertPath?.isLocked = false
        case .expert:
            break
        }
    }

    // MARK: - Certificate Issuance

    private func issueCertificate(for topic: Topic, user: User, modelContext: ModelContext) {
        let existingCerts = user.certificates.filter { $0.topicTitle == topic.title }
        guard existingCerts.isEmpty else { return }

        let totalMinutes = user.progressRecords
            .filter { $0.topicID == topic.id }
            .reduce(0) { $0 + $1.timeSpentMinutes }

        let totalLessons = topic.learningPaths.reduce(0) { $0 + $1.lessons.count }

        let certificate = Certificate(
            topicTitle: topic.title,
            beginnerCompletedAt: topic.beginnerPath?.lessons.compactMap(\.completedAt).max(),
            intermediateCompletedAt: topic.intermediatePath?.lessons.compactMap(\.completedAt).max(),
            expertCompletedAt: topic.expertPath?.lessons.compactMap(\.completedAt).max(),
            totalHoursSpent: Double(totalMinutes) / 60.0,
            lessonsCompleted: totalLessons
        )
        certificate.owner = user
        modelContext.insert(certificate)
    }

    // MARK: - Progress Queries

    func hasCompletedLesson(_ lessonID: UUID, user: User) -> Bool {
        user.progressRecords.contains { $0.lessonID == lessonID }
    }

    func hasCompletedPath(topicID: UUID, difficulty: PathDifficulty, user: User) -> Bool {
        let records = user.progressRecords.filter {
            $0.topicID == topicID && $0.pathDifficulty == difficulty
        }
        return !records.isEmpty
    }

    func totalTimeSpent(for user: User) -> TimeInterval {
        let totalMinutes = user.progressRecords.reduce(0) { $0 + $1.timeSpentMinutes }
        return Double(totalMinutes) * 60
    }

    func averageQuizScore(for user: User) -> Double? {
        let scores = user.progressRecords.compactMap(\.quizScore)
        guard !scores.isEmpty else { return nil }
        return scores.reduce(0, +) / Double(scores.count)
    }

    func topicProgress(topicID: UUID, user: User) -> [PathDifficulty: Int] {
        var progress: [PathDifficulty: Int] = [:]
        for record in user.progressRecords where record.topicID == topicID {
            progress[record.pathDifficulty, default: 0] += 1
        }
        return progress
    }
}
