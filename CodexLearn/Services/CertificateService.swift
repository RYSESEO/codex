import Foundation
import SwiftUI
import SwiftData

/// Manages certificate generation, rendering, and sharing.
final class CertificateService: ObservableObject {

    static let shared = CertificateService()

    private init() {}

    // MARK: - Certificate Rendering

    @MainActor
    func renderCertificateImage(for certificate: Certificate, userName: String) -> UIImage? {
        let renderer = ImageRenderer(content: CertificateRenderView(
            certificate: certificate,
            userName: userName
        ))
        renderer.scale = 3.0
        return renderer.uiImage
    }

    // MARK: - Certificate Sharing

    @MainActor
    func shareCertificate(_ certificate: Certificate, userName: String) -> [Any] {
        var items: [Any] = []

        let text = """
        I earned a CodexLearn certificate in \(certificate.topicTitle)! 🎓
        Certificate: \(certificate.formattedCertificateNumber)
        Completed \(certificate.lessonsCompleted) lessons in \(String(format: "%.1f", certificate.totalHoursSpent)) hours.
        """
        items.append(text)

        if let image = renderCertificateImage(for: certificate, userName: userName) {
            items.append(image)
        }

        return items
    }

    // MARK: - Certificate Validation

    func validateCertificate(number: String, user: User) -> Certificate? {
        user.certificates.first {
            $0.formattedCertificateNumber == number
        }
    }

    func allCertificates(for user: User) -> [Certificate] {
        user.certificates.sorted { $0.issuedAt > $1.issuedAt }
    }
}

/// Internal SwiftUI view used to render certificate images for sharing.
private struct CertificateRenderView: View {
    let certificate: Certificate
    let userName: String

    var body: some View {
        VStack(spacing: 24) {
            Text("CERTIFICATE OF COMPLETION")
                .font(.system(size: 28, weight: .bold, design: .serif))
                .foregroundStyle(.primary)

            Rectangle()
                .frame(height: 2)
                .foregroundStyle(.accent)
                .padding(.horizontal, 40)

            Text("This certifies that")
                .font(.system(size: 16, design: .serif))
                .foregroundStyle(.secondary)

            Text(userName)
                .font(.system(size: 32, weight: .semibold, design: .serif))

            Text("has successfully completed all learning paths in")
                .font(.system(size: 16, design: .serif))
                .foregroundStyle(.secondary)

            Text(certificate.topicTitle)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(.accent)

            HStack(spacing: 32) {
                VStack {
                    Text("\(certificate.lessonsCompleted)")
                        .font(.title2.bold())
                    Text("Lessons")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                VStack {
                    Text(String(format: "%.1f", certificate.totalHoursSpent))
                        .font(.title2.bold())
                    Text("Hours")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text(certificate.formattedCertificateNumber)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(.secondary)

            Text(certificate.issuedAt.formatted(date: .long, time: .omitted))
                .font(.system(size: 14, design: .serif))
                .foregroundStyle(.secondary)
        }
        .padding(48)
        .frame(width: 600, height: 420)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .shadow(radius: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.accent, lineWidth: 3)
        )
    }
}
