import SwiftUI
import SwiftData

struct LearningPathView: View {
    let path: LearningPath
    let user: User
    @Bindable var viewModel: LearningPathViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    pathHeader
                    lessonsSection
                }
                .padding()
            }
            .navigationTitle(path.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .sheet(item: $viewModel.selectedLesson) { lesson in
                LessonView(
                    lesson: lesson,
                    user: user,
                    viewModel: viewModel
                )
            }
        }
    }

    // MARK: - Header

    private var pathHeader: some View {
        VStack(spacing: 12) {
            let stats = viewModel.pathStats(for: path)

            HStack(spacing: 24) {
                VStack {
                    Text("\(stats.completedLessons)/\(stats.totalLessons)")
                        .font(.title3.bold())
                    Text("Lessons")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                VStack {
                    Text("\(Int(stats.completionPercentage))%")
                        .font(.title3.bold())
                    Text("Complete")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                VStack {
                    Text(String(format: "%.1fh", stats.estimatedHoursRemaining))
                        .font(.title3.bold())
                    Text("Remaining")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            ProgressView(value: stats.completionPercentage, total: 100)
                .tint(difficultyColor)

            if path.isCompleted {
                Label("Path Completed!", systemImage: "checkmark.seal.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.green)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
        )
    }

    // MARK: - Lessons

    private var lessonsSection: some View {
        VStack(spacing: 0) {
            ForEach(Array(path.sortedLessons.enumerated()), id: \.element.id) { index, lesson in
                LessonRow(
                    lesson: lesson,
                    index: index,
                    isLast: index == path.sortedLessons.count - 1
                ) {
                    viewModel.startLesson(lesson)
                }
            }
        }
    }

    private var difficultyColor: Color {
        switch path.difficulty {
        case .beginner: return .green
        case .intermediate: return .orange
        case .expert: return .red
        }
    }
}

private struct LessonRow: View {
    let lesson: Lesson
    let index: Int
    let isLast: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Timeline indicator
                VStack(spacing: 0) {
                    Circle()
                        .fill(lesson.isCompleted ? Color.green : Color.gray.opacity(0.3))
                        .frame(width: 32, height: 32)
                        .overlay {
                            if lesson.isCompleted {
                                Image(systemName: "checkmark")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                            } else {
                                Text("\(index + 1)")
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                            }
                        }

                    if !isLast {
                        Rectangle()
                            .fill(lesson.isCompleted ? Color.green.opacity(0.3) : Color.gray.opacity(0.15))
                            .frame(width: 2, height: 40)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(lesson.title)
                            .font(.subheadline.bold())
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        Image(systemName: lesson.lessonType.iconName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text(lesson.lessonDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack {
                        Label("\(lesson.estimatedMinutes) min", systemImage: "clock")
                        if lesson.hasQuiz {
                            Label("Quiz", systemImage: "questionmark.circle")
                        }
                    }
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
