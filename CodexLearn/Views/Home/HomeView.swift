import SwiftUI
import SwiftData

struct HomeView: View {
    let user: User
    @Bindable var topicVM: TopicViewModel
    @State private var showNewTopic = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    greetingSection
                    statsSection
                    activeTopicsSection
                    completedTopicsSection
                }
                .padding()
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showNewTopic = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .disabled(!user.canAddTopic)
                }
            }
            .sheet(isPresented: $showNewTopic) {
                TopicSubmissionView(user: user, viewModel: topicVM)
            }
        }
    }

    // MARK: - Greeting

    private var greetingSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greetingText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(user.displayName)
                    .font(.title.bold())
            }
            Spacer()
            subscriptionBadge
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning,"
        case 12..<17: return "Good afternoon,"
        default: return "Good evening,"
        }
    }

    private var subscriptionBadge: some View {
        Text(user.subscriptionTier.displayName)
            .font(.caption.bold())
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(user.subscriptionTier == .free ? .gray.opacity(0.2) : .accent.opacity(0.2))
            )
            .foregroundStyle(user.subscriptionTier == .free ? .secondary : .accent)
    }

    // MARK: - Stats

    private var statsSection: some View {
        HStack(spacing: 16) {
            StatCard(
                title: "Active",
                value: "\(user.activeTopicCount)",
                subtitle: "of \(user.maxConcurrentTopics)",
                icon: "book.fill",
                color: .blue
            )
            StatCard(
                title: "Completed",
                value: "\(user.topics.filter { $0.status == .completed }.count)",
                subtitle: "topics",
                icon: "checkmark.circle.fill",
                color: .green
            )
            StatCard(
                title: "Certificates",
                value: "\(user.certificates.count)",
                subtitle: "earned",
                icon: "rosette",
                color: .orange
            )
        }
    }

    // MARK: - Active Topics

    private var activeTopicsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Active Topics", icon: "flame.fill")

            let activeTopics = user.topics.filter { $0.status == .active }
            if activeTopics.isEmpty {
                EmptyStateCard(
                    icon: "plus.circle",
                    title: "No Active Topics",
                    subtitle: "Submit a topic to start learning"
                )
            } else {
                ForEach(activeTopics) { topic in
                    NavigationLink {
                        TopicDetailView(topic: topic, user: user)
                    } label: {
                        TopicCardView(topic: topic)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Completed Topics

    private var completedTopicsSection: some View {
        let completed = user.topics.filter { $0.status == .completed }
        return Group {
            if !completed.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Completed", icon: "checkmark.seal.fill")

                    ForEach(completed) { topic in
                        NavigationLink {
                            TopicDetailView(topic: topic, user: user)
                        } label: {
                            TopicCardView(topic: topic)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
