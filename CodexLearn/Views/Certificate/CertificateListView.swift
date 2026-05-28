import SwiftUI

struct CertificateListView: View {
    let user: User
    @Bindable var viewModel: CertificateViewModel

    var body: some View {
        NavigationStack {
            Group {
                let certs = viewModel.certificates(for: user)
                if certs.isEmpty {
                    emptyCertificates
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            statsHeader
                            certificatesList(certs)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Certificates")
            .searchable(text: $viewModel.searchText, prompt: "Search certificates")
            .sheet(item: $viewModel.selectedCertificate) { cert in
                CertificateDetailView(
                    certificate: cert,
                    userName: user.displayName,
                    viewModel: viewModel
                )
            }
        }
    }

    // MARK: - Stats Header

    private var statsHeader: some View {
        HStack(spacing: 16) {
            StatCard(
                title: "Total",
                value: "\(viewModel.totalCertificates(for: user))",
                subtitle: "certificates",
                icon: "rosette",
                color: .orange
            )
            StatCard(
                title: "Hours",
                value: String(format: "%.0f", viewModel.totalHoursLearned(for: user)),
                subtitle: "learned",
                icon: "clock.fill",
                color: .blue
            )
            StatCard(
                title: "Lessons",
                value: "\(viewModel.totalLessonsCompleted(for: user))",
                subtitle: "completed",
                icon: "checkmark.circle.fill",
                color: .green
            )
        }
    }

    // MARK: - Certificates List

    private func certificatesList(_ certs: [Certificate]) -> some View {
        ForEach(certs) { cert in
            Button {
                viewModel.selectedCertificate = cert
            } label: {
                CertificateCard(certificate: cert)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Empty State

    private var emptyCertificates: some View {
        ContentUnavailableView {
            Label("No Certificates Yet", systemImage: "rosette")
        } description: {
            Text("Complete all three paths (beginner, intermediate, expert) for a topic to earn your first certificate.")
        }
    }
}

private struct CertificateCard: View {
    let certificate: Certificate

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "rosette")
                    .font(.title2)
                    .foregroundStyle(.orange)

                VStack(alignment: .leading, spacing: 2) {
                    Text(certificate.topicTitle)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(certificate.formattedCertificateNumber)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }

            HStack {
                Label("\(certificate.lessonsCompleted) lessons", systemImage: "list.bullet")
                Spacer()
                Label(String(format: "%.1fh", certificate.totalHoursSpent), systemImage: "clock")
                Spacer()
                Label(certificate.issuedAt.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.orange.opacity(0.2))
        )
    }
}
