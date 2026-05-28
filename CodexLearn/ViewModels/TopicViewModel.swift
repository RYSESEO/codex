import Foundation
import SwiftUI
import SwiftData

@Observable
final class TopicViewModel {
    var topicTitle = ""
    var topicDescription = ""
    var isSubmitting = false
    var showError = false
    var errorMessage = ""
    var showSuccess = false
    var generationProgress: Double = 0

    private let topicService = TopicService.shared
    private let aiAgent = AIAgentService.shared

    var isFormValid: Bool {
        !topicTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        topicTitle.count >= 2 &&
        topicTitle.count <= 100
    }

    var isGenerating: Bool {
        aiAgent.isGenerating
    }

    func submitTopic(for user: User, modelContext: ModelContext) async -> Topic? {
        guard isFormValid else { return nil }

        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let topic = try await topicService.createTopic(
                title: topicTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                description: topicDescription.trimmingCharacters(in: .whitespacesAndNewlines),
                for: user,
                modelContext: modelContext
            )
            showSuccess = true
            resetForm()
            return topic
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            return nil
        }
    }

    func archiveTopic(_ topic: Topic, modelContext: ModelContext) {
        topicService.archiveTopic(topic, modelContext: modelContext)
    }

    func deleteTopic(_ topic: Topic, modelContext: ModelContext) {
        topicService.deleteTopic(topic, modelContext: modelContext)
    }

    private func resetForm() {
        topicTitle = ""
        topicDescription = ""
    }
}
