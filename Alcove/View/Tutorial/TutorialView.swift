import SwiftUI

struct TutorialView: View {
    @AppStorage("hasCompletedTutorial") private var hasCompletedTutorial = false
    @State private var currentPage = 0
    @State private var showPaywall = false

    private let pages: [TutorialPage] = [
        TutorialPage(
            imageName: "tutorial_1",
            title: String(localized: "Anthologyはお気に入りの記事やコンテンツのリンクを美しくコレクションできるブックマークアプリです"),
            subtitle: nil
        ),
        TutorialPage(
            imageName: "tutorial_2",
            title: String(localized: "3つのサムネイルデザイン"),
            subtitle: String(localized: "リンクサムネイルを①リンク先の画像、②画像のぼかしデザイン、③プリセットのデザインから選ぶことができます")
        ),
        TutorialPage(
            imageName: "tutorial_3",
            title: String(localized: "カテゴリで整理"),
            subtitle: String(localized: "カテゴリを作成してブックマークを整理しましょう")
        ),
        TutorialPage(
            imageName: "tutorial_4",
            title: String(localized: "Anthology Pro"),
            subtitle: String(localized: "Anthology Proにアップグレードするとさまざまな追加機能ができます")
        ),
        TutorialPage(
            imageName: "tutorial_5",
            title: String(localized: "アートのようなブックマーク体験を"),
            subtitle: nil
        ),
    ]

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        tutorialPageView(page: page, index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    @ViewBuilder
    private func tutorialPageView(page: TutorialPage, index: Int) -> some View {
        VStack(spacing: 0) {
            // Image area — 60% of screen
            GeometryReader { geo in
                ZStack {
                    Color(UIColor.systemGray5)
                    Image(page.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                }
            }
            .frame(height: UIScreen.main.bounds.height * 0.6)

            // Message area — remaining 40%
            VStack(spacing: 0) {
                if index == 0 {
                    // Page 1: single message style
                    Text(page.title)
                        .font(.title2.weight(.medium))
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 32)
                        .padding(.top, 20)
                } else {
                    // Pages 2-5: bold title + light description
                    Text(page.title)
                        .font(.title.bold())
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 32)
                        .padding(.top, 20)

                    if let subtitle = page.subtitle {
                        Text(subtitle)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 32)
                            .padding(.top, 8)
                    }
                }

                Spacer()

                // Page-specific buttons (fixed position from bottom)
                if index == 3 {
                    tutorialButton("Anthology Pro を見る") {
                        showPaywall = true
                    }
                } else if index == 4 {
                    tutorialButton("始める") {
                        hasCompletedTutorial = true
                    }
                }

                Spacer()
                    .frame(height: 48)
            }
        }
    }

    private func tutorialButton(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.45, green: 0.35, blue: 0.65),
                            Color(red: 0.35, green: 0.25, blue: 0.55),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding(.horizontal, 32)
    }
}

private struct TutorialPage {
    let imageName: String
    let title: String
    let subtitle: String?
}

#Preview {
    TutorialView()
}