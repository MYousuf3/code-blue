import SwiftUI

struct TagChip: View {
    let title: String
    var selected: Bool = false

    var body: some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(selected ? Color.white : AppTheme.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(selected ? AppTheme.primary : Color.white.opacity(0.9))
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(AppTheme.primary.opacity(selected ? 0 : 0.4), lineWidth: 1)
            )
    }
}
