import SwiftUI
import SwiftData

private extension View {
    func glassButton() -> some View {
        self
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(.white)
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
    @State private var showingList = false
    @State private var showingAddSheet = false
    @State private var showingCategorySheet = false
    @State private var currentCategory: Category?

    var body: some View {
        ZStack(alignment: .bottom) {
            if showingList {
                
                // -------- HomeListView -------

                HomeListView(currentCategory: $currentCategory)
                    .transition(.opacity)
            } else {

                // -------- HomeCarouselView -------

                HomeCarouselView(currentCategory: $currentCategory)
                    .transition(.opacity)
            }

            HStack(spacing: 12) {
                Spacer()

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
                        showingList.toggle()
                    }
                } label: {
                    Image(systemName: showingList ? "square.stack" : "list.bullet")
                        .rotationEffect(showingList ? .degrees(90) : .degrees(0))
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
            .padding(.trailing, 20)
            .padding(.bottom, 24)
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
