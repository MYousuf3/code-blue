import SwiftUI

struct ProgressRingView: View {
    let title: String
    let value: Double

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(AppTheme.accent.opacity(0.25), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: min(max(value, 0), 1))
                    .stroke(AppTheme.primary, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(value * 100))%")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primary)
            }
            .frame(width: 88, height: 88)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
