import SwiftUI
import SwiftData

struct TopicSubmissionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let user: User
    @Bindable var viewModel: TopicViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    formSection
                    tipsSection
                }
                .padding()
            }
            .navigationTitle("New Topic")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Topic Created!", isPresented: $viewModel.showSuccess) {
                Button("Start Learning") { dismiss() }
            } message: {
                Text("Your learning paths are being generated. This may take a moment.")
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage)
            }
            .disabled(viewModel.isSubmitting)
            .overlay {
                if viewModel.isSubmitting {
                    generatingOverlay
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(.accent)

            Text("What do you want to learn?")
                .font(.title2.bold())

            Text("Our AI expert will create personalized beginner, intermediate, and expert learning paths for you.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Form

    private var formSection: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Topic")
                    .font(.subheadline.bold())
                TextField("e.g., Machine Learning, Guitar, Photography", text: $viewModel.topicTitle)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                Text("\(viewModel.topicTitle.count)/100 characters")
                    .font(.caption2)
                    .foregroundStyle(viewModel.topicTitle.count > 100 ? .red : .secondary)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Details (optional)")
                    .font(.subheadline.bold())
                TextEditor(text: $viewModel.topicDescription)
                    .frame(minHeight: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.quaternary)
                    )
                Text("Add any specific focus areas or goals")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Button {
                Task {
                    let _ = await viewModel.submitTopic(for: user, modelContext: modelContext)
                }
            } label: {
                Text("Generate Learning Paths")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.isFormValid ? Color.accentColor : Color.gray)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!viewModel.isFormValid || viewModel.isSubmitting)

            if !user.canAddTopic {
                Label(
                    "You've reached your topic limit. Upgrade or complete a topic.",
                    systemImage: "exclamationmark.triangle"
                )
                .font(.caption)
                .foregroundStyle(.orange)
            }
        }
    }

    // MARK: - Tips

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tips for great results")
                .font(.subheadline.bold())

            TipRow(icon: "lightbulb.fill", text: "Be specific: \"iOS Development with SwiftUI\" works better than \"Programming\"")
            TipRow(icon: "target", text: "Add context about your goals in the details field")
            TipRow(icon: "clock", text: "Generation takes 30-60 seconds depending on complexity")
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.accent.opacity(0.05))
        )
    }

    // MARK: - Generating Overlay

    private var generatingOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.accent)

                Text("Generating Learning Paths...")
                    .font(.headline)

                Text("Our AI is becoming an expert in your topic and designing your curriculum.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.regularMaterial)
            )
            .padding(40)
        }
    }
}

private struct TipRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.accent)
                .frame(width: 16)
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
