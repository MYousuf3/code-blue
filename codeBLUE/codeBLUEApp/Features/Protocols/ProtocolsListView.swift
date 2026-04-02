import SwiftUI

struct ProtocolsListView: View {
    @EnvironmentObject private var store: AppStore

    @State private var query = ""
    @State private var filter: AppStore.ProtocolListFilter = .all
    @State private var showDisclaimer = false

    private var items: [EMSProtocol] {
        store.protocolsForList(query: query, filter: filter)
    }

    var body: some View {
        ZStack {
            AppTheme.gradient.ignoresSafeArea()

            VStack(spacing: 12) {
                Picker("Filter", selection: $filter) {
                    ForEach(AppStore.ProtocolListFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 10)

                if items.isEmpty {
                    Spacer()
                    Text("No protocols match this filter.")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(items) { protocolItem in
                                NavigationLink {
                                    ProtocolDetailView(protocolItem: protocolItem)
                                        .onAppear {
                                            store.markRecent(protocolID: protocolItem.id)
                                        }
                                } label: {
                                    ProtocolRowView(
                                        protocolItem: protocolItem,
                                        isFavorite: store.isFavorite(protocolID: protocolItem.id)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                    }
                }
            }
        }
        .navigationTitle("Protocols")
        .searchable(text: $query, prompt: "Search protocol, alias, or abbreviation")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showDisclaimer = true
                } label: {
                    Image(systemName: "info.circle")
                }
            }
        }
        .sheet(isPresented: $showDisclaimer) {
            DisclaimerView { showDisclaimer = false }
        }
    }
}
