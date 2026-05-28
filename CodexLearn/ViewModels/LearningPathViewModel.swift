import Foundation
import SwiftUI
import SwiftData

@Observable
final class LearningPathViewModel {
    var selectedPath: LearningPath?
    var selectedLesson: Lesson?
    var showLockedAlert = false
    var quizAnswers: [UUID: Int] = [:]
    var lessonStartTime: Date?
    var showCompletionAnimation = false

    private let progressService = ProgressService.shared
    private let subscriptionService = SubscriptionService.shared

    // MARK: - Path Access

    func selectPath(_ path: LearningPath, user: User) {
        if path.isLocked && !subscriptionService.canAccessPath(difficulty: path.difficulty, user: user) {
            showLockedAlert = true
            return
        }
        selectedPath = path
    }

    func startLesson(_ lesson: Lesson) {
        selectedLesson = lesson
        lessonStartTime = Date()
        quizAnswers = [:]
    }

    // MARK: - Lesson Completion

    func completeLesson(_ lesson: Lesson, user: User, modelContext: ModelContext) {
        let timeSpent: Int
        if let startTime = lessonStartTime {
            timeSpent = max(1, Int(Date().timeIntervalSince(startTime) / 60))
        } else {
            timeSpent = lesson.estimatedMinutes
        }

        let quizScore = calculateQuizScore(for: lesson)

        if user.subscriptionTier == .free,
           let path = lesson.learningPath,
           path.difficulty != .beginner {
            subscriptionService.consumeDailyCredit(for: user, modelContext: modelContext)
        }

        progressService.completeLesson(
            lesson,
            for: user,
            timeSpentMinutes: timeSpent,
            quizScore: quizScore,
            modelContext: modelContext
        )

        showCompletionAnimation = true
        advanceToNextLesson()
    }

    // MARK: - Quiz Handling

    func submitQuizAnswer(questionID: UUID, answerIndex: Int) {
        quizAnswers[questionID] = answerIndex
    }

    func calculateQuizScore(for lesson: Lesson) -> Double? {
        guard lesson.hasQuiz else { return nil }
        let questions = lesson.sortedQuizQuestions
        guard !questions.isEmpty else { return nil }

        let correctCount = questions.filter { q in
            quizAnswers[q.id] == q.correctAnswerIndex
        }.count

        return Double(correctCount) / Double(questions.count) * 100
    }

    var allQuizQuestionsAnswered: Bool {
        guard let lesson = selectedLesson, lesson.hasQuiz else { return true }
        return lesson.quizQuestions.allSatisfy { quizAnswers[$0.id] != nil }
    }

    // MARK: - Navigation

    private func advanceToNextLesson() {
        guard let currentLesson = selectedLesson,
              let path = currentLesson.learningPath else { return }

        let sorted = path.sortedLessons
        guard let currentIndex = sorted.firstIndex(where: { $0.id == currentLesson.id }),
              currentIndex + 1 < sorted.count else {
            selectedLesson = nil
            return
        }

        selectedLesson = sorted[currentIndex + 1]
        lessonStartTime = Date()
        quizAnswers = [:]
    }

    // MARK: - Stats

    func pathStats(for path: LearningPath) -> PathStats {
        PathStats(
            totalLessons: path.lessons.count,
            completedLessons: path.completedLessonCount,
            completionPercentage: path.completionPercentage,
            estimatedHoursRemaining: estimatedRemainingHours(for: path)
        )
    }

    private func estimatedRemainingHours(for path: LearningPath) -> Double {
        let remainingMinutes = path.lessons
            .filter { !$0.isCompleted }
            .reduce(0) { $0 + $1.estimatedMinutes }
        return Double(remainingMinutes) / 60.0
    }
}

struct PathStats {
    let totalLessons: Int
    let completedLessons: Int
    let completionPercentage: Double
    let estimatedHoursRemaining: Double
}
