import SwiftUI

struct DifficultyButton: View {
    let difficulty: CardDifficulty
    let isSelected: Bool
    let action: () -> Void

    private var label: String {
        switch difficulty {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }

    private var color: Color {
        switch difficulty {
        case .easy: return Color.green
        case .medium: return Color.orange
        case .hard: return Color.red
        }
    }

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? Color.white : color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isSelected ? color : color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Mark \(label)")
    }
}
