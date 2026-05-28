import SwiftUI
import SwiftData

struct TopicDetailView: View {
    let topic: Topic
    let user: User
    @State private var learningPathVM = LearningPathViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                topicHeader
                pathsSection
            }
            .padding()
        }
        .navigationTitle(topic.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $learningPathVM.selectedPath) { path in
            LearningPathView(
                path: path,
                user: user,
                viewModel: learningPathVM
            )
        }
        .alert("Path Locked", isPresented: $learningPathVM.showLockedAlert) {
            Button("Upgrade") {}
            Button("Use Daily Credit") {}
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Upgrade to Pro or use your daily credit to access this path.")
        }
    }

    // MARK: - Header

    private var topicHeader: some View {
        VStack(spacing: 16) {
            Image(systemName: topic.iconName)
                .font(.system(size: 48))
                .foregroundStyle(.accent)

            Text(topic.topicDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 24) {
                VStack {
                    Text("\(Int(topic.overallProgress))%")
                        .font(.title2.bold())
                    Text("Progress")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                VStack {
                    Text("\(topic.learningPaths.flatMap(\.lessons).count)")
                        .font(.title2.bold())
                    Text("Lessons")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                VStack {
                    let hours = topic.learningPaths.reduce(0.0) { $0 + $1.estimatedHours }
                    Text(String(format: "%.0f", hours))
                        .font(.title2.bold())
                    Text("Hours")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Paths

    private var pathsSection: some View {
        VStack(spacing: 16) {
            let sortedPaths = topic.learningPaths.sorted { $0.difficulty < $1.difficulty }
            ForEach(sortedPaths) { path in
                PathCard(path: path) {
                    learningPathVM.selectPath(path, user: user)
                }
            }
        }
    }
}

private struct PathCard: View {
    let path: LearningPath
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: path.difficulty.iconName)
                        .foregroundStyle(difficultyColor)
                    Text(path.difficulty.displayName)
                        .font(.caption.bold())
                        .foregroundStyle(difficultyColor)

                    Spacer()

                    if path.isLocked {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.secondary)
                    } else if path.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                }

                Text(path.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)

                Text(path.pathDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack {
                    Label("\(path.lessons.count) lessons", systemImage: "list.bullet")
                    Spacer()
                    Label(String(format: "%.0fh", path.estimatedHours), systemImage: "clock")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if !path.isLocked && !path.lessons.isEmpty {
                    ProgressView(value: path.completionPercentage, total: 100)
                        .tint(difficultyColor)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(path.isLocked ? .secondary.opacity(0.3) : difficultyColor.opacity(0.3))
            )
            .opacity(path.isLocked ? 0.7 : 1.0)
        }
        .buttonStyle(.plain)
    }

    private var difficultyColor: Color {
        switch path.difficulty {
        case .beginner: return .green
        case .intermediate: return .orange
        case .expert: return .red
        }
    }
}
