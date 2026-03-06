import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @State private var showingList = false
    @State private var showingAddSheet = false
    @State private var showingCategorySheet = false

    var body: some View {
        ZStack(alignment: .bottom) {
            if showingList {
                
                // -------- HomeListView -------

                HomeListView()
                    .transition(.opacity)
            } else {

                // -------- HomeCarouselView -------

                HomeCarouselView()
                    .transition(.opacity)
            }

            HStack(spacing: 12) {
                Spacer()

                // -------- Category Button -------

                Button {
                    showingCategorySheet = true
                } label: {
                    Image(systemName: "folder")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 50)
                        .background(Color(white: 0.25))
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
                }

                // -------- Toggle Button -------

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        showingList.toggle()
                    }
                } label: {
                    Image(systemName: showingList ? "square.stack" : "list.bullet")
                        .rotationEffect(showingList ? .degrees(90) : .degrees(0))
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 50)
                        .background(Color(white: 0.25))
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
                }

                // -------- Add Button -------

                Button {
                    showingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 50)
                        .background(Color(white: 0.25))
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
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
