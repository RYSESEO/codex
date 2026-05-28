import Foundation
import SwiftUI

@Observable
final class CertificateViewModel {
    var selectedCertificate: Certificate?
    var showShareSheet = false
    var shareItems: [Any] = []
    var searchText = ""

    private let certificateService = CertificateService.shared

    func certificates(for user: User) -> [Certificate] {
        let all = certificateService.allCertificates(for: user)
        if searchText.isEmpty { return all }
        return all.filter {
            $0.topicTitle.localizedCaseInsensitiveContains(searchText)
        }
    }

    @MainActor
    func shareCertificate(_ certificate: Certificate, userName: String) {
        shareItems = certificateService.shareCertificate(certificate, userName: userName)
        showShareSheet = true
    }

    func totalCertificates(for user: User) -> Int {
        user.certificates.count
    }

    func totalHoursLearned(for user: User) -> Double {
        user.certificates.reduce(0) { $0 + $1.totalHoursSpent }
    }

    func totalLessonsCompleted(for user: User) -> Int {
        user.certificates.reduce(0) { $0 + $1.lessonsCompleted }
    }
}
