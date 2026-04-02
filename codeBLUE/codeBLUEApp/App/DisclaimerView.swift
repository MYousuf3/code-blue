import SwiftUI

struct DisclaimerView: View {
    let acceptAction: () -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.gradient.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Safety Disclaimer")
                            .font(.title.bold())
                            .foregroundStyle(AppTheme.primary)

                        GlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("codeBLUE is an educational and reference tool.")
                                    .font(.headline)
                                Text("This app does not replace local EMS protocols, medical direction, physician oversight, or your scope of practice. Always follow your agency-approved protocol and online medical control.")
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Button(action: acceptAction) {
                            Text("I Understand")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(AppTheme.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
