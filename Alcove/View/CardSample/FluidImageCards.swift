import SwiftUI

// MARK: - Fluid Image Card

/// ImageSet背景のカードビュー
struct FluidImageCard: View {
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

            // テキストが読みやすくなるよう下部にグラデーションオーバーレイ
            LinearGradient(
                colors: [.clear, .black.opacity(0.4)],
                startPoint: .top,
                endPoint: .bottom
            )

            fluidCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Shared Text Overlay

private func fluidCardText(title: String, domain: String, size: BookCardSize) -> some View {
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

// MARK: - Fluid Image Style Enum

/// 全5種のFluid Imageスタイル
enum FluidImageStyle: Int, CaseIterable, Identifiable {
    case black = 0
    case blue = 1
    case green = 2
    case purple = 3
    case red = 4

    var id: Int { rawValue }

    var imageName: String {
        switch self {
        case .black: "ThemeFluidBlack"
        case .blue: "ThemeFluidBlue"
        case .green: "ThemeFluidGreen"
        case .purple: "ThemeFluidPurple"
        case .red: "ThemeFluidRed"
        }
    }

    var displayName: String {
        switch self {
        case .black: "Fluid Black"
        case .blue: "Fluid Blue"
        case .green: "Fluid Green"
        case .purple: "Fluid Purple"
        case .red: "Fluid Red"
        }
    }

    @ViewBuilder
    func cardView(title: String, domain: String, size: BookCardSize) -> some View {
        FluidImageCard(title: title, domain: domain, size: size, imageName: imageName)
    }
}

// MARK: - Preview

#Preview("Fluid Image Cards - All") {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
            ForEach(FluidImageStyle.allCases) { style in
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

#Preview("Fluid Image Cards - Large") {
    ScrollView(.horizontal) {
        HStack(spacing: 16) {
            ForEach(FluidImageStyle.allCases) { style in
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