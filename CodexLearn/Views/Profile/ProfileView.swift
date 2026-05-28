import SwiftUI
import SwiftData

struct ProfileView: View {
    let user: User
    @Bindable var authVM: AuthViewModel
    @State private var showDeleteConfirmation = false
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            List {
                profileSection
                statsSection
                accountSection
            }
            .navigationTitle("Profile")
            .alert("Delete Account", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) { deleteAccount() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete your account and all data. This cannot be undone.")
            }
        }
    }

    // MARK: - Profile

    private var profileSection: some View {
        Section {
            HStack(spacing: 16) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.accent)

                VStack(alignment: .leading, spacing: 4) {
                    Text(user.displayName)
                        .font(.title3.bold())
                    Text(user.email)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("Member since \(user.createdAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 8)
        }
    }

    // MARK: - Stats

    private var statsSection: some View {
        Section("Learning Stats") {
            StatRow(label: "Active Topics", value: "\(user.activeTopicCount)")
            StatRow(label: "Completed Topics", value: "\(user.topics.filter { $0.status == .completed }.count)")
            StatRow(label: "Certificates Earned", value: "\(user.certificates.count)")
            StatRow(label: "Subscription", value: user.subscriptionTier.displayName)

            if user.subscriptionTier == .free {
                HStack {
                    Text("Daily Credits")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(user.hasDailyCreditAvailable ? "Available" : "Used Today")
                        .foregroundStyle(user.hasDailyCreditAvailable ? .green : .orange)
                }
            }
        }
    }

    // MARK: - Account

    private var accountSection: some View {
        Section("Account") {
            Button {
                authVM.signOut()
            } label: {
                Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                    .foregroundStyle(.primary)
            }

            Button(role: .destructive) {
                showDeleteConfirmation = true
            } label: {
                Label("Delete Account", systemImage: "trash")
                    .foregroundStyle(.red)
            }
        }
    }

    private func deleteAccount() {
        modelContext.delete(user)
        try? modelContext.save()
        authVM.signOut()
    }
}

private struct StatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .bold()
        }
    }
}
