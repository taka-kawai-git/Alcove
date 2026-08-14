import SwiftUI

// MARK: - Marble Image Card

/// ImageSet背景のカードビュー（Marbleシリーズ）
struct MarbleImageCard: View {
    let title: String
    let domain: String
    let size: BookCardSize
    let imageName: String

    var body: some View {
        ZStack {
            Image(imageName)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: size.width, height: size.height)
                .clipped()

            LinearGradient(
                colors: [.clear, .black.opacity(0.4)],
                startPoint: .top,
                endPoint: .bottom
            )

            marbleCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Shared Text Overlay

private func marbleCardText(title: String, domain: String, size: BookCardSize) -> some View {
    VStack(alignment: .leading, spacing: size.textSpacing) {
        Spacer()
        Text(title)
            .font(.system(size: size.titleFontSize, weight: .semibold))
            .minimumScaleFactor(size.titleMinScaleFactor)
            .lineLimit(size.titleLineLimit)
            .truncationMode(.tail)
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.5), radius: 8, y: 2)
            .frame(maxWidth: .infinity, alignment: .leading)
        Text(domain)
            .font(.system(size: size.domainFontSize))
            .foregroundStyle(.white.opacity(0.7))
            .lineLimit(1)
            .truncationMode(.tail)
        Spacer()
            .frame(height: size.bottomSpacer)
    }
    .padding(size.textPadding)
}

// MARK: - Marble Image Style Enum

/// 全5種のMarble Imageスタイル
enum MarbleImageStyle: Int, CaseIterable, Identifiable {
    case style1 = 0
    case style2 = 1
    case style3 = 2
    case style4 = 3
    case style5 = 4

    var id: Int { rawValue }

    var imageName: String {
        switch self {
        case .style1: "ThemeMarble1"
        case .style2: "ThemeMarble2"
        case .style3: "ThemeMarble3"
        case .style4: "ThemeMarble4"
        case .style5: "ThemeMarble5"
        }
    }

    var displayName: String {
        switch self {
        case .style1: "Marble 1"
        case .style2: "Marble 2"
        case .style3: "Marble 3"
        case .style4: "Marble 4"
        case .style5: "Marble 5"
        }
    }

    @ViewBuilder
    func cardView(title: String, domain: String, size: BookCardSize) -> some View {
        MarbleImageCard(title: title, domain: domain, size: size, imageName: imageName)
    }
}

// MARK: - Preview

#Preview("Marble Image Cards - All") {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
            ForEach(MarbleImageStyle.allCases) { style in
                VStack(spacing: 4) {
                    style.cardView(title: "記事タイトルのサンプル", domain: "example.com", size: .small)
                        .frame(width: 100, height: 142)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                    Text(style.displayName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
    }
}

#Preview("Marble Image Cards - Large") {
    ScrollView(.horizontal) {
        HStack(spacing: 16) {
            ForEach(MarbleImageStyle.allCases) { style in
                VStack(spacing: 8) {
                    style.cardView(title: "何度も読みたい記事のタイトル", domain: "example.com/article", size: .large)
                        .frame(width: 240, height: 340)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.25), radius: 8, x: 2, y: 4)
                    Text(style.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
    }
}
