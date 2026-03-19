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
    @AppStorage("hasCompletedTutorial") private var hasCompletedTutorial = false

    var body: some View {
        Group {
            // DEBUG: チュートリアルを常に表示するには if true { に変更
            if !hasCompletedTutorial {
                TutorialView()
            } else if let viewModel {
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
