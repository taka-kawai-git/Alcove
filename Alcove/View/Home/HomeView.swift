import SwiftUI
import SwiftData

private extension View {
    func glassButton() -> some View {
        self
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(.primary)
            .frame(width: 50, height: 50)
            .background(
                Circle()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.5), .white.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.5
                            )
                    )
            )
            .clipShape(Circle())
            .shadow(color: .black.opacity(0.2), radius: 10, y: 4)
    }
}

private enum DisplayMode: CaseIterable {
    case carouselLarge
    case carouselSmall
    case list

    var icon: String {
        switch self {
        case .carouselLarge: return "square.stack"
        case .carouselSmall: return "square.grid.2x2"
        case .list: return "list.bullet"
        }
    }

    var next: DisplayMode {
        let all = Self.allCases
        let index = all.firstIndex(of: self)!
        return all[(index + 1) % all.count]
    }
}

struct HomeView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @State private var displayMode: DisplayMode = .carouselLarge
    @State private var showingAddSheet = false
    @State private var showingCategorySheet = false
    @State private var showingPaywall = false
    @State private var currentCategory: Category?

    var body: some View {
        ZStack(alignment: .bottom) {
            switch displayMode {
            case .carouselLarge:
                HomeCarouselView(currentCategory: $currentCategory)
                    .transition(.opacity)
            case .carouselSmall:
                HomeCarouselViewSmall(currentCategory: $currentCategory)
                    .transition(.opacity)
            case .list:
                HomeListView(currentCategory: $currentCategory)
                    .transition(.opacity)
            }

            HStack(spacing: 12) {
                Spacer()

                // -------- Pro Button -------

                Button {
                    showingPaywall = true
                } label: {
                    Image(systemName: "crown")
                        .glassButton()
                }

                // -------- Category Button -------

                Button {
                    showingCategorySheet = true
                } label: {
                    Image(systemName: "folder")
                        .glassButton()
                }

                // -------- Toggle Button -------

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        displayMode = displayMode.next
                    }
                } label: {
                    Image(systemName: displayMode.next.icon)
                        .glassButton()
                }

                // -------- Add Button -------

                Button {
                    viewModel.selectedCategory = currentCategory
                    showingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                        .glassButton()
                }
            }
            .buttonStyle(.plain)
            .padding(.trailing, 20)
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $showingPaywall) {
            PaywallView()
        }
        .sheet(isPresented: $showingAddSheet) {
            AddBookmarkView()
        }
        .sheet(isPresented: $showingCategorySheet) {
            CategoryManagementView()
        }
    }
}

#Preview {
    HomeView()
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}
