import SwiftUI

// MARK: - Blur Gradient Card

/// 静的画像ベースの Blur カード（プリセット）
struct BlurGradientCard: View {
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

            blurCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Abstract Blur Card

struct AbstractBlurCard: View {
    let title: String
    let domain: String
    let size: BookCardSize

    var body: some View {
        BlurGradientCard(title: title, domain: domain, size: size, imageName: "ThemeBlur7")
    }
}

// MARK: - Shared Text Overlay

private func blurCardText(title: String, domain: String, size: BookCardSize) -> some View {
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

// MARK: - Blur Gradient Style Enum

/// 全6種のBlurグラデーションスタイル
enum BlurGradientStyle: Int, CaseIterable, Identifiable {
    case sunsetEmber = 0
    case roseQuartz = 1
    case lavenderMist = 2
    case oceanVivid = 3
    case arcticIce = 4
    case electricStorm = 5

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .sunsetEmber: "Sunset Ember"
        case .roseQuartz: "Rose Quartz"
        case .lavenderMist: "Lavender Mist"
        case .oceanVivid: "Ocean Vivid"
        case .arcticIce: "Arctic Ice"
        case .electricStorm: "Electric Storm"
        }
    }

    var imageName: String {
        switch self {
        case .sunsetEmber: "ThemeBlur1"
        case .roseQuartz: "ThemeBlur2"
        case .lavenderMist: "ThemeBlur3"
        case .oceanVivid: "ThemeBlur4"
        case .arcticIce: "ThemeBlur5"
        case .electricStorm: "ThemeBlur6"
        }
    }

    @ViewBuilder
    func cardView(title: String, domain: String, size: BookCardSize) -> some View {
        BlurGradientCard(title: title, domain: domain, size: size, imageName: imageName)
    }
}

// MARK: - Preview

#Preview("Blur Gradient Cards - All 7") {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
            ForEach(BlurGradientStyle.allCases) { style in
                VStack(spacing: 4) {
                    style.cardView(title: "記事タイトルのサンプル", domain: "example.com", size: .small)
                        .frame(width: 100, height: 142)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                    Text(style.displayName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            VStack(spacing: 4) {
                AbstractBlurCard(title: "記事タイトルのサンプル", domain: "example.com", size: .small)
                    .frame(width: 100, height: 142)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                Text("Abstract Blur")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }
}

#Preview("Blur Gradient Cards - Large") {
    ScrollView(.horizontal) {
        HStack(spacing: 16) {
            ForEach(BlurGradientStyle.allCases) { style in
                VStack(spacing: 8) {
                    style.cardView(title: "何度も読みたい記事のタイトル", domain: "example.com/article", size: .large)
                        .frame(width: 240, height: 340)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    Text(style.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
    }
}
