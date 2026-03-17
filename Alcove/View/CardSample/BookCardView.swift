import SwiftUI

// MARK: - Main BookCardView

struct BookCardView: View {
    let title: String
    let url: String
    let designStyle: Int
    var ogImageURL: String? = nil
    var size: BookCardSize = .large

    private var domain: String {
        URL(string: url)?.host ?? url
    }

    /// OGP画像URLが有効かどうか
    private var hasValidOGImage: Bool {
        guard let ogImageURL, !ogImageURL.isEmpty else { return false }
        return true
    }

    var body: some View {
        Group {
            if designStyle == CardDesign.ogImage.rawValue, hasValidOGImage {
                OGImageCard(title: title, domain: domain, ogImageURL: ogImageURL!, size: size)
            } else if designStyle == CardDesign.ogImageClear.rawValue, hasValidOGImage {
                OGImageClearCard(title: title, domain: domain, ogImageURL: ogImageURL!, size: size)
            } else {
                presetDesign
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: size.cornerRadius))
        .shadow(color: .black.opacity(0.25), radius: size.shadowRadius, x: 2, y: 4)
    }

    @ViewBuilder
    private var presetDesign: some View {
        let design = CardDesign(rawValue: designStyle)
        if let blurStyle = design?.blurGradientStyle {
            blurStyle.cardView(title: title, domain: domain, size: size)
        } else if design == .abstractBlur {
            AbstractBlurCard(title: title, domain: domain, size: size)
        } else {
            // 不明なdesignStyle（廃止済みClassic 0-4含む）はハッシュで振り分け
            let fallbackIndex = abs(title.hashValue) % BlurGradientStyle.allCases.count
            let fallbackStyle = BlurGradientStyle.allCases[fallbackIndex]
            fallbackStyle.cardView(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Design Enum

enum CardDesign: Int, CaseIterable {
//    // Classic Book (5種)
//    case classicRed = 0
//    case classicNavy = 1
//    case classicGreen = 2
//    case classicBrown = 3
//    case classicPurple = 4
    // Abstract Blur
    case abstractBlur = 5
    // OGP Image
    case ogImage = 6
    case ogImageClear = 7
    // Blur Gradient (6種)
    case blurSunsetEmber = 8
    case blurRoseQuartz = 9
    case blurLavenderMist = 10
    case blurOceanVivid = 11
    case blurArcticIce = 12
    case blurElectricStorm = 13

//    static func classicTheme(for style: Int) -> ClassicBookTheme {
//        ClassicBookTheme.allThemes[style % ClassicBookTheme.allThemes.count]
//    }

    /// designStyle Int から対応する BlurGradientStyle を返す（8〜13）
    var blurGradientStyle: BlurGradientStyle? {
        if rawValue >= 8, rawValue <= 13 {
            return BlurGradientStyle(rawValue: rawValue - 8)
        }
        return nil
    }
}

// MARK: - Card Size

enum BookCardSize {
    case large
    case medium
    case small
    case extraSmall

    var width: CGFloat {
        switch self {
        case .large: return 240
        case .medium: return 170
        case .small: return 100
        case .extraSmall: return 56
        }
    }

    var height: CGFloat {
        switch self {
        case .large: return 340
        case .medium: return 241
        case .small: return 142
        case .extraSmall: return 80
        }
    }

    var titleFontSize: CGFloat {
        switch self {
        case .large: return 24
        case .medium: return 17
        case .small: return 12
        case .extraSmall: return 7
        }
    }

    var domainFontSize: CGFloat {
        switch self {
        case .large: return 10
        case .medium: return 8
        case .small: return 6
        case .extraSmall: return 4
        }
    }

    var textSpacing: CGFloat {
        switch self {
        case .large: return 8
        case .medium: return 6
        case .small: return 4
        case .extraSmall: return 2
        }
    }

    var textPadding: CGFloat {
        switch self {
        case .large: return 20
        case .medium: return 14
        case .small: return 8
        case .extraSmall: return 4
        }
    }

    var bottomSpacer: CGFloat {
        switch self {
        case .large: return 8
        case .medium: return 4
        case .small: return 2
        case .extraSmall: return 1
        }
    }

    var cornerRadius: CGFloat {
        switch self {
        case .large: return 16
        case .medium: return 10
        case .small: return 4
        case .extraSmall: return 3
        }
    }

    var shadowRadius: CGFloat {
        switch self {
        case .large: return 8
        case .medium: return 6
        case .small: return 4
        case .extraSmall: return 2
        }
    }

    var titleMinScaleFactor: CGFloat {
        switch self {
        case .large: return 0.2
        case .medium: return 0.6
        case .small: return 1.0
        case .extraSmall: return 1.0
        }
    }

    var titleLineLimit: Int? {
        switch self {
        case .large: return nil
        case .medium: return 4
        case .small: return 3
        case .extraSmall: return 2
        }
    }

    var blurRadius: CGFloat {
        switch self {
        case .large: return 20
        case .medium: return 14
        case .small: return 10
        case .extraSmall: return 6
        }
    }
}

// MARK: - Previews

#Preview("All Designs") {
    ScrollView(.horizontal) {
        HStack(spacing: 16) {
            ForEach(CardDesign.allCases, id: \.rawValue) { design in
                VStack(spacing: 8) {
                    BookCardView(title: "何度も読みたい記事のタイトル", url: "https://example.com/article", designStyle: design.rawValue, size: .large)
                    Text("\(design.rawValue)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
    }
}