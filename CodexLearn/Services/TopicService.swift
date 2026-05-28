import Foundation
import SwiftData

/// Manages topic lifecycle: creation, generation, and archiving.
final class TopicService: ObservableObject {

    static let shared = TopicService()

    private let aiAgent = AIAgentService.shared

    @Published var isCreatingTopic = false

    private init() {}

    // MARK: - Topic Creation

    func createTopic(
        title: String,
        description: String,
        for user: User,
        modelContext: ModelContext
    ) async throws -> Topic {
        guard user.canAddTopic else {
            throw TopicError.topicLimitReached(max: user.maxConcurrentTopics)
        }

        let existingTopics = user.topics.filter {
            $0.title.lowercased() == title.lowercased() &&
            ($0.status == .active || $0.status == .completed)
        }
        guard existingTopics.isEmpty else {
            throw TopicError.duplicateTopic
        }

        isCreatingTopic = true
        defer { isCreatingTopic = false }

        let topic = Topic(title: title, topicDescription: description)
        topic.owner = user
        modelContext.insert(topic)
        try? modelContext.save()

        do {
            let generatedContent = try await aiAgent.generateLearningPaths(
                for: title, description: description
            )
            populateTopic(topic, with: generatedContent, for: user, modelContext: modelContext)
            topic.status = .active
            try? modelContext.save()
        } catch {
            topic.status = .archived
            try? modelContext.save()
            throw TopicError.generationFailed(error.localizedDescription)
        }

        return topic
    }

    // MARK: - Content Population

    private func populateTopic(
        _ topic: Topic,
        with content: GeneratedContent,
        for user: User,
        modelContext: ModelContext
    ) {
        for generatedPath in content.paths {
            guard let difficulty = PathDifficulty(rawValue: generatedPath.difficulty) else { continue }

            let isLocked: Bool
            switch difficulty {
            case .beginner: isLocked = false
            case .intermediate, .expert:
                isLocked = user.subscriptionTier == .free
            }

            let path = LearningPath(
                difficulty: difficulty,
                title: generatedPath.title,
                pathDescription: generatedPath.description,
                estimatedHours: generatedPath.estimatedHours,
                isLocked: isLocked
            )
            path.topic = topic
            modelContext.insert(path)

            for (index, generatedLesson) in generatedPath.lessons.enumerated() {
                let lessonType = LessonType(rawValue: generatedLesson.lessonType) ?? .reading

                let lesson = Lesson(
                    title: generatedLesson.title,
                    lessonDescription: generatedLesson.description,
                    content: generatedLesson.content,
                    orderIndex: index,
                    estimatedMinutes: generatedLesson.estimatedMinutes,
                    lessonType: lessonType
                )
                lesson.learningPath = path
                modelContext.insert(lesson)

                if let quizQuestions = generatedLesson.quizQuestions {
                    for (qIndex, gq) in quizQuestions.enumerated() {
                        let question = QuizQuestion(
                            question: gq.question,
                            options: gq.options,
                            correctAnswerIndex: gq.correctAnswerIndex,
                            explanation: gq.explanation,
                            orderIndex: qIndex
                        )
                        question.lesson = lesson
                        modelContext.insert(question)
                    }
                }
            }
        }
    }

    // MARK: - Topic Management

    func archiveTopic(_ topic: Topic, modelContext: ModelContext) {
        topic.status = .archived
        topic.updatedAt = Date()
        try? modelContext.save()
    }

    func deleteTopic(_ topic: Topic, modelContext: ModelContext) {
        modelContext.delete(topic)
        try? modelContext.save()
    }
}

enum TopicError: LocalizedError {
    case topicLimitReached(max: Int)
    case duplicateTopic
    case generationFailed(String)

    var errorDescription: String? {
        switch self {
        case .topicLimitReached(let max):
            return "You can have a maximum of \(max) active topics. Archive or complete a topic first."
        case .duplicateTopic:
            return "You already have an active or completed topic with this name."
        case .generationFailed(let msg):
            return "Failed to generate learning paths: \(msg)"
        }
    }
}
