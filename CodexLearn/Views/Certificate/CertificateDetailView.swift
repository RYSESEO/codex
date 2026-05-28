import SwiftUI

struct CertificateDetailView: View {
    let certificate: Certificate
    let userName: String
    @Bindable var viewModel: CertificateViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    certificatePreview
                    detailsSection
                    shareButton
                }
                .padding()
            }
            .navigationTitle("Certificate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .sheet(isPresented: $viewModel.showShareSheet) {
                ActivityViewController(items: viewModel.shareItems)
            }
        }
    }

    // MARK: - Certificate Preview

    private var certificatePreview: some View {
        VStack(spacing: 24) {
            Image(systemName: "rosette")
                .font(.system(size: 64))
                .foregroundStyle(.orange)

            Text("CERTIFICATE OF COMPLETION")
                .font(.system(size: 18, weight: .bold, design: .serif))
                .kerning(3)

            Rectangle()
                .frame(height: 2)
                .foregroundStyle(.accent)
                .padding(.horizontal, 40)

            Text(userName)
                .font(.system(size: 28, weight: .semibold, design: .serif))

            Text("has mastered")
                .font(.system(size: 14, design: .serif))
                .foregroundStyle(.secondary)

            Text(certificate.topicTitle)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.accent)
                .multilineTextAlignment(.center)

            Text(certificate.formattedCertificateNumber)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.tertiary)
        }
        .padding(32)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.background)
                .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.orange.opacity(0.3), lineWidth: 2)
        )
    }

    // MARK: - Details

    private var detailsSection: some View {
        VStack(spacing: 16) {
            DetailRow(label: "Issued", value: certificate.issuedAt.formatted(date: .long, time: .omitted))

            if let date = certificate.beginnerCompletedAt {
                DetailRow(label: "Beginner Completed", value: date.formatted(date: .abbreviated, time: .omitted))
            }
            if let date = certificate.intermediateCompletedAt {
                DetailRow(label: "Intermediate Completed", value: date.formatted(date: .abbreviated, time: .omitted))
            }
            if let date = certificate.expertCompletedAt {
                DetailRow(label: "Expert Completed", value: date.formatted(date: .abbreviated, time: .omitted))
            }

            DetailRow(label: "Lessons Completed", value: "\(certificate.lessonsCompleted)")
            DetailRow(label: "Total Hours", value: String(format: "%.1f", certificate.totalHoursSpent))
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
        )
    }

    // MARK: - Share

    private var shareButton: some View {
        Button {
            viewModel.shareCertificate(certificate, userName: userName)
        } label: {
            Label("Share Certificate", systemImage: "square.and.arrow.up")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.accent)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.bold())
        }
    }
}

/// UIKit wrapper for sharing content.
struct ActivityViewController: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
