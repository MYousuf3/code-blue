import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                ProtocolsListView()
            }
            .tabItem {
                Label("Protocols", systemImage: "list.bullet.clipboard")
            }
            .tag(0)

            NavigationStack {
                LearnHomeView()
            }
            .tabItem {
                Label("Learn", systemImage: "brain.head.profile")
            }
            .tag(1)
        }
        .tint(AppTheme.primary)
        .background(AppTheme.gradient.ignoresSafeArea())
        .sheet(isPresented: Binding(get: { !store.disclaimerAccepted }, set: { _ in })) {
            DisclaimerView {
                store.setDisclaimerAccepted()
            }
            .interactiveDismissDisabled(true)
        }
    }
}
