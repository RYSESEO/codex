import SwiftUI
import SwiftData

struct LessonView: View {
    let lesson: Lesson
    let user: User
    @Bindable var viewModel: LearningPathViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var showQuiz = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    lessonHeader
                    contentSection

                    if lesson.hasQuiz {
                        quizSection
                    }

                    completionSection
                }
                .padding()
            }
            .navigationTitle(lesson.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .overlay {
                if viewModel.showCompletionAnimation {
                    completionOverlay
                }
            }
        }
    }

    // MARK: - Header

    private var lessonHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(lesson.lessonType.displayName, systemImage: lesson.lessonType.iconName)
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(.accent.opacity(0.1)))
                    .foregroundStyle(.accent)

                Spacer()

                Label("\(lesson.estimatedMinutes) min", systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(lesson.lessonDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if lesson.isCompleted {
                Label("Completed", systemImage: "checkmark.circle.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.green)
            }
        }
    }

    // MARK: - Content

    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(lesson.content)
                .font(.body)
                .lineSpacing(6)
        }
    }

    // MARK: - Quiz

    private var quizSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Divider()

            Text("Knowledge Check")
                .font(.title3.bold())

            ForEach(lesson.sortedQuizQuestions) { question in
                QuizQuestionView(
                    question: question,
                    selectedAnswer: viewModel.quizAnswers[question.id],
                    onSelect: { index in
                        viewModel.submitQuizAnswer(questionID: question.id, answerIndex: index)
                    }
                )
            }
        }
    }

    // MARK: - Completion

    private var completionSection: some View {
        Group {
            if !lesson.isCompleted {
                Button {
                    viewModel.completeLesson(lesson, user: user, modelContext: modelContext)
                } label: {
                    Label("Mark as Complete", systemImage: "checkmark.circle")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(canComplete ? Color.accentColor : Color.gray)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(!canComplete)

                if lesson.hasQuiz && !viewModel.allQuizQuestionsAnswered {
                    Text("Complete the quiz to finish this lesson")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private var canComplete: Bool {
        !lesson.isCompleted && (!lesson.hasQuiz || viewModel.allQuizQuestionsAnswered)
    }

    // MARK: - Completion Overlay

    private var completionOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "party.popper.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.accent)

                Text("Lesson Complete!")
                    .font(.title2.bold())

                if let score = viewModel.calculateQuizScore(for: lesson) {
                    Text("Quiz Score: \(Int(score))%")
                        .font(.headline)
                        .foregroundStyle(score >= 70 ? .green : .orange)
                }

                Button("Continue") {
                    viewModel.showCompletionAnimation = false
                    dismiss()
                }
                .font(.headline)
                .padding(.horizontal, 32)
                .padding(.vertical, 12)
                .background(.accent)
                .foregroundStyle(.white)
                .clipShape(Capsule())
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.regularMaterial)
            )
        }
    }
}

// MARK: - Quiz Question View

struct QuizQuestionView: View {
    let question: QuizQuestion
    let selectedAnswer: Int?
    let onSelect: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question.question)
                .font(.subheadline.bold())

            ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                Button {
                    onSelect(index)
                } label: {
                    HStack {
                        Image(systemName: selectedAnswer == index ? "circle.fill" : "circle")
                            .foregroundStyle(optionColor(for: index))

                        Text(option)
                            .font(.subheadline)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)

                        Spacer()
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(optionBackground(for: index))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(optionColor(for: index).opacity(0.3))
                    )
                }
                .buttonStyle(.plain)
                .disabled(selectedAnswer != nil)
            }

            if selectedAnswer != nil {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: question.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(question.isCorrect ? .green : .red)
                    Text(question.explanation)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(question.isCorrect ? .green.opacity(0.1) : .red.opacity(0.1))
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.background)
                .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
        )
    }

    private func optionColor(for index: Int) -> Color {
        guard let selected = selectedAnswer else { return .secondary }
        if index == question.correctAnswerIndex { return .green }
        if index == selected { return .red }
        return .secondary
    }

    private func optionBackground(for index: Int) -> Color {
        guard let selected = selectedAnswer else {
            return .clear
        }
        if index == question.correctAnswerIndex { return .green.opacity(0.1) }
        if index == selected && selected != question.correctAnswerIndex { return .red.opacity(0.1) }
        return .clear
    }
}
