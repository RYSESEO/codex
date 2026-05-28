import SwiftUI

struct MainTabView: View {
    let user: User
    @Bindable var authVM: AuthViewModel
    @State private var selectedTab: Tab = .home
    @State private var topicVM = TopicViewModel()
    @State private var certificateVM = CertificateViewModel()
    @State private var subscriptionVM = SubscriptionViewModel()

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(user: user, topicVM: topicVM)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(Tab.home)

            CertificateListView(user: user, viewModel: certificateVM)
                .tabItem {
                    Label("Certificates", systemImage: "rosette")
                }
                .tag(Tab.certificates)

            SubscriptionView(user: user, viewModel: subscriptionVM)
                .tabItem {
                    Label("Subscription", systemImage: "crown.fill")
                }
                .tag(Tab.subscription)

            ProfileView(user: user, authVM: authVM)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(Tab.profile)
        }
    }
}

enum Tab: Hashable {
    case home
    case certificates
    case subscription
    case profile
}
