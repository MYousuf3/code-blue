import SwiftUI

struct ProtocolDetailView: View {
    @EnvironmentObject private var store: AppStore
    let protocolItem: EMSProtocol

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                GlassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(protocolItem.category)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppTheme.primary)
                            Spacer()
                            Button {
                                store.toggleFavorite(protocolID: protocolItem.id)
                            } label: {
                                Label(
                                    store.isFavorite(protocolID: protocolItem.id) ? "Saved" : "Save",
                                    systemImage: store.isFavorite(protocolID: protocolItem.id) ? "star.fill" : "star"
                                )
                                .font(.subheadline.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(AppTheme.primary)
                        }

                        Text("Overview")
                            .font(.headline)
                            .foregroundStyle(AppTheme.primary)
                        Text(protocolItem.overview)
                            .font(.body)
                    }
                }

                StepSectionCard(title: "Indications", items: protocolItem.indications)
                StepSectionCard(title: "Signs / Symptoms", items: protocolItem.signsSymptoms)
                StepSectionCard(title: "Assessment", items: protocolItem.assessment)
                StepSectionCard(title: "Immediate Actions", items: protocolItem.immediateActions)
                StepSectionCard(title: "Treatment Steps", items: protocolItem.treatmentSteps)
                StepSectionCard(title: "Contraindications", items: protocolItem.contraindications)
                StepSectionCard(title: "Transport Notes", items: protocolItem.transportNotes)

                if protocolItem.adultNotes.isEmpty == false {
                    StepSectionCard(title: "Adult Notes", items: protocolItem.adultNotes)
                }

                if protocolItem.pediatricNotes.isEmpty == false {
                    StepSectionCard(title: "Pediatric Notes", items: protocolItem.pediatricNotes)
                }

                if protocolItem.medications.isEmpty == false {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Medications / Dosages")
                                .font(.headline)
                                .foregroundStyle(AppTheme.primary)

                            ForEach(Array(protocolItem.medications.enumerated()), id: \.offset) { _, med in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(med.name)
                                        .font(.subheadline.weight(.semibold))
                                    Text("Dose: \(med.dose) | Route: \(med.route)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    Text(med.notes)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Last Updated")
                            .font(.headline)
                            .foregroundStyle(AppTheme.primary)
                        Text("Protocol: \(protocolItem.lastUpdated)")
                            .font(.subheadline)
                        Text("Review Date: \(protocolItem.reviewDate)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Content Package: \(store.metadata.packageUpdatedAt) (v\(store.metadata.packageVersion))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Source: \(protocolItem.source)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(16)
        }
        .background(AppTheme.gradient.ignoresSafeArea())
        .navigationTitle(protocolItem.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
