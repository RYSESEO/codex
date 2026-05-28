import SwiftUI

extension Color {
    static let theme = ColorTheme()
}

struct ColorTheme {
    let accent = Color.accentColor
    let background = Color(uiColor: .systemBackground)
    let secondaryBackground = Color(uiColor: .secondarySystemBackground)
    let text = Color(uiColor: .label)
    let secondaryText = Color(uiColor: .secondaryLabel)

    let beginnerGreen = Color.green
    let intermediateOrange = Color.orange
    let expertRed = Color.red
    let certificateGold = Color.orange

    func difficultyColor(for difficulty: PathDifficulty) -> Color {
        switch difficulty {
        case .beginner: return beginnerGreen
        case .intermediate: return intermediateOrange
        case .expert: return expertRed
        }
    }
}
