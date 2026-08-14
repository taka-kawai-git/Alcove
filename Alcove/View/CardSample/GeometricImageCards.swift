import SwiftUI

// MARK: - Geometric Image Card

/// ImageSet背景のカードビュー（Geometricシリーズ）
struct GeometricImageCard: View {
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

            geometricCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Shared Text Overlay

private func geometricCardText(title: String, domain: String, size: BookCardSize) -> some View {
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

// MARK: - Geometric Image Style Enum

/// 全5種のGeometric Imageスタイル
enum GeometricImageStyle: Int, CaseIterable, Identifiable {
    case style1 = 0
    case style2 = 1
    case style3 = 2
    case style4 = 3
    case style5 = 4

    var id: Int { rawValue }

    var imageName: String {
        switch self {
        case .style1: "ThemeGeometric1"
        case .style2: "ThemeGeometric2"
        case .style3: "ThemeGeometric3"
        case .style4: "ThemeGeometric4"
        case .style5: "ThemeGeometric5"
        }
    }

    var displayName: String {
        switch self {
        case .style1: "Geometric 1"
        case .style2: "Geometric 2"
        case .style3: "Geometric 3"
        case .style4: "Geometric 4"
        case .style5: "Geometric 5"
        }
    }

    @ViewBuilder
    func cardView(title: String, domain: String, size: BookCardSize) -> some View {
        GeometricImageCard(title: title, domain: domain, size: size, imageName: imageName)
    }
}

// MARK: - Preview

#Preview("Geometric Image Cards - All") {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
            ForEach(GeometricImageStyle.allCases) { style in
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

#Preview("Geometric Image Cards - Large") {
    ScrollView(.horizontal) {
        HStack(spacing: 16) {
            ForEach(GeometricImageStyle.allCases) { style in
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