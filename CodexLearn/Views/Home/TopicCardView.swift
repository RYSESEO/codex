import SwiftUI

struct TopicCardView: View {
    let topic: Topic

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: topic.iconName)
                    .font(.title2)
                    .foregroundStyle(.accent)

                VStack(alignment: .leading, spacing: 2) {
                    Text(topic.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(topic.topicDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                statusBadge
            }

            if topic.status == .active {
                ProgressView(value: topic.overallProgress, total: 100)
                    .tint(.accent)

                HStack {
                    Text("\(Int(topic.overallProgress))% complete")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text("\(topic.learningPaths.count) paths")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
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
                .stroke(.quaternary)
        )
    }

    private var statusBadge: some View {
        Group {
            switch topic.status {
            case .generating:
                ProgressView()
                    .scaleEffect(0.8)
            case .active:
                Image(systemName: "circle.fill")
                    .font(.caption2)
                    .foregroundStyle(.green)
            case .completed:
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            case .archived:
                Image(systemName: "archivebox.fill")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
