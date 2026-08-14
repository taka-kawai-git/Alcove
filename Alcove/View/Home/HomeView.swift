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

struct HomeView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @AppStorage(DisplayMode.carouselLarge.storageKey) private var isCarouselLargeEnabled = true
    @AppStorage(DisplayMode.carouselSmall.storageKey) private var isCarouselSmallEnabled = true
    @AppStorage(DisplayMode.list.storageKey) private var isListEnabled = true
    @State private var displayMode: DisplayMode = .carouselLarge
    @State private var showingAddSheet = false
    @State private var showingSettings = false
    @State private var currentCategory: Category?

    private var enabledModes: [DisplayMode] {
        let modes = DisplayMode.allCases.filter { mode in
            switch mode {
            case .carouselLarge: return isCarouselLargeEnabled
            case .carouselSmall: return isCarouselSmallEnabled
            case .list:          return isListEnabled
            }
        }
        return modes.isEmpty ? [.carouselLarge] : modes
    }

    private var nextMode: DisplayMode {
        let all = enabledModes
        let index = all.firstIndex(of: displayMode) ?? -1
        return all[(index + 1) % all.count]
    }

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
                // -------- Settings Button -------

                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .glassButton()
                }

                Spacer()

                // -------- Toggle Button -------

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        displayMode = nextMode
                    }
                } label: {
                    Image(systemName: nextMode.icon)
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
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddBookmarkView()
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .onAppear { syncDisplayModeWithEnabled() }
        .onChange(of: isCarouselLargeEnabled) { _, _ in syncDisplayModeWithEnabled() }
        .onChange(of: isCarouselSmallEnabled) { _, _ in syncDisplayModeWithEnabled() }
        .onChange(of: isListEnabled) { _, _ in syncDisplayModeWithEnabled() }
    }

    private func syncDisplayModeWithEnabled() {
        let modes = enabledModes
        if !modes.contains(displayMode), let first = modes.first {
            displayMode = first
        }
    }
}

#Preview {
    HomeView()
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}
