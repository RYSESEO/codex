import Foundation
import SwiftData

@Model
final class Certificate {
    @Attribute(.unique) var id: UUID
    var topicTitle: String
    var issuedAt: Date
    var certificateNumber: String
    var beginnerCompletedAt: Date?
    var intermediateCompletedAt: Date?
    var expertCompletedAt: Date?
    var totalHoursSpent: Double
    var lessonsCompleted: Int

    var owner: User?

    var formattedCertificateNumber: String {
        "CX-\(certificateNumber.prefix(8).uppercased())"
    }

    init(
        id: UUID = UUID(),
        topicTitle: String,
        beginnerCompletedAt: Date?,
        intermediateCompletedAt: Date?,
        expertCompletedAt: Date?,
        totalHoursSpent: Double,
        lessonsCompleted: Int
    ) {
        self.id = id
        self.topicTitle = topicTitle
        self.issuedAt = Date()
        self.certificateNumber = UUID().uuidString
        self.beginnerCompletedAt = beginnerCompletedAt
        self.intermediateCompletedAt = intermediateCompletedAt
        self.expertCompletedAt = expertCompletedAt
        self.totalHoursSpent = totalHoursSpent
        self.lessonsCompleted = lessonsCompleted
    }
}
