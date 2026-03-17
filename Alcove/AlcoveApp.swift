import SwiftUI
import SwiftData
import RevenueCat

@main
struct AlcoveApp: App {
    // TODO: Replace with your actual RevenueCat API key
    private static let revenueCatAPIKey = "appl_CiHuTFIANJZxzbFbsmmMdAXqVrZ"

    init() {
        Purchases.configure(withAPIKey: Self.revenueCatAPIKey)
    }

    var body: some Scene {
        WindowGroup {
            HomeViewWrapper()
        }
        .modelContainer(for: [BookmarkItem.self, Category.self])
    }
}

struct HomeViewWrapper: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: BookmarkViewModel?

    var body: some View {
        Group {
            if let viewModel {
                HomeView()
                    .environment(viewModel)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = BookmarkViewModel(modelContext: modelContext)
            }
        }
    }
}
