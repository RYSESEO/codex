import Foundation

/// Service responsible for AI-powered learning path generation.
/// When a user submits a topic, the agent transitions to an expert in that domain
/// and designs beginner, intermediate, and expert learning paths.
final class AIAgentService: ObservableObject {

    static let shared = AIAgentService()

    @Published var isGenerating = false
    @Published var generationProgress: Double = 0

    private init() {}

    // MARK: - Learning Path Generation

    /// Generates all three learning paths for a given topic.
    /// The AI agent becomes an expert in the topic and crafts structured curricula.
    func generateLearningPaths(for topicTitle: String, description: String) async throws -> GeneratedContent {
        isGenerating = true
        generationProgress = 0

        defer {
            Task { @MainActor in
                self.isGenerating = false
                self.generationProgress = 0
            }
        }

        let systemPrompt = buildExpertSystemPrompt(topic: topicTitle)
        let userPrompt = buildGenerationPrompt(topic: topicTitle, description: description)

        let request = AIRequest(
            systemPrompt: systemPrompt,
            userPrompt: userPrompt,
            temperature: 0.7,
            maxTokens: 8000
        )

        let response = try await executeRequest(request)
        let content = try parseGeneratedContent(from: response)

        return content
    }

    // MARK: - Expert Persona

    private func buildExpertSystemPrompt(topic: String) -> String {
        """
        You are now an expert educator and curriculum designer specializing in \(topic). \
        You have deep, comprehensive knowledge spanning from foundational concepts to \
        cutting-edge advanced topics in this field. Your role is to design structured \
        learning paths that progressively build understanding.

        Design principles:
        - Each path should be self-contained but build upon concepts from easier paths
        - Lessons should be practical and include real-world applications
        - Include quizzes to test understanding at key checkpoints
        - Beginner: No prior knowledge assumed, 8-12 lessons
        - Intermediate: Assumes beginner completion, 10-15 lessons
        - Expert: Assumes intermediate completion, 12-18 lessons
        """
    }

    private func buildGenerationPrompt(topic: String, description: String) -> String {
        """
        Generate a complete learning curriculum for: \(topic)
        Additional context: \(description)

        For each difficulty level (beginner, intermediate, expert), provide:
        1. Path title and description
        2. Estimated completion hours
        3. Ordered lessons with:
           - Title
           - Description
           - Content (detailed lesson material in markdown)
           - Estimated minutes
           - Lesson type (reading, interactive, quiz, project)
        4. Quiz questions for quiz-type lessons with:
           - Question text
           - 4 options
           - Correct answer index
           - Explanation

        Return the response as structured JSON matching the GeneratedContent schema.
        """
    }

    // MARK: - API Communication

    private func executeRequest(_ request: AIRequest) async throws -> String {
        guard let apiURL = URL(string: APIConfig.aiEndpoint) else {
            throw AIAgentError.invalidURL
        }

        var urlRequest = URLRequest(url: apiURL)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(APIConfig.apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.timeoutInterval = 120

        let body = try JSONEncoder().encode(request)
        urlRequest.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIAgentError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw AIAgentError.serverError(statusCode: httpResponse.statusCode)
        }

        guard let responseString = String(data: data, encoding: .utf8) else {
            throw AIAgentError.decodingFailed
        }

        return responseString
    }

    private func parseGeneratedContent(from response: String) throws -> GeneratedContent {
        guard let data = response.data(using: .utf8) else {
            throw AIAgentError.decodingFailed
        }
        return try JSONDecoder().decode(GeneratedContent.self, from: data)
    }
}

// MARK: - Supporting Types

struct AIRequest: Codable {
    let systemPrompt: String
    let userPrompt: String
    let temperature: Double
    let maxTokens: Int
}

struct GeneratedContent: Codable {
    let paths: [GeneratedPath]
}

struct GeneratedPath: Codable {
    let difficulty: String
    let title: String
    let description: String
    let estimatedHours: Double
    let lessons: [GeneratedLesson]
}

struct GeneratedLesson: Codable {
    let title: String
    let description: String
    let content: String
    let estimatedMinutes: Int
    let lessonType: String
    let quizQuestions: [GeneratedQuizQuestion]?
}

struct GeneratedQuizQuestion: Codable {
    let question: String
    let options: [String]
    let correctAnswerIndex: Int
    let explanation: String
}

enum AIAgentError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int)
    case decodingFailed
    case generationFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid API URL configuration."
        case .invalidResponse: return "Received an invalid response from the server."
        case .serverError(let code): return "Server error with status code: \(code)."
        case .decodingFailed: return "Failed to decode the AI response."
        case .generationFailed(let msg): return "Generation failed: \(msg)"
        }
    }
}

struct APIConfig {
    static var aiEndpoint: String {
        ProcessInfo.processInfo.environment["AI_API_ENDPOINT"] ?? "https://api.openai.com/v1/chat/completions"
    }

    static var apiKey: String {
        ProcessInfo.processInfo.environment["AI_API_KEY"] ?? ""
    }
}
