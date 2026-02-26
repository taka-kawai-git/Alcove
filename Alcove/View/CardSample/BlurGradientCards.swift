import SwiftUI

// MARK: - Blur Gradient Card Protocol

/// 共通のBlurグラデーションカードインターフェース
protocol BlurGradientCard: View {
    var title: String { get }
    var domain: String { get }
    var size: BookCardSize { get }
}

// MARK: - 0: Abstract Blur — パープル×ブルー×マゼンタ（元祖）

struct AbstractBlurCard: View, BlurGradientCard {
    let title: String
    let domain: String
    let size: BookCardSize

    var body: some View {
        ZStack {
            Color.blurCardUnderlayer
            Canvas { context, canvasSize in
                let w = canvasSize.width
                let h = canvasSize.height
                context.fill(Path(CGRect(origin: .zero, size: canvasSize)), with: .color(Color(red: 0.2, green: 0.35, blue: 0.3)))
                let blob1 = Path(ellipseIn: CGRect(x: w * -0.2, y: h * -0.05, width: w * 1.0, height: h * 0.8))
                context.fill(blob1, with: .color(Color(red: 0.1, green: 0.5, blue: 0.35).opacity(0.8)))
                let blob2 = Path(ellipseIn: CGRect(x: w * 0.2, y: h * 0.2, width: w * 1.0, height: h * 0.7))
                context.fill(blob2, with: .color(Color(red: 0.15, green: 0.3, blue: 0.65).opacity(0.7)))
                let blob3 = Path(ellipseIn: CGRect(x: w * -0.05, y: h * 0.4, width: w * 0.8, height: h * 0.7))
                context.fill(blob3, with: .color(Color(red: 0.15, green: 0.55, blue: 0.4).opacity(0.6)))
                let blob4 = Path(ellipseIn: CGRect(x: w * 0.3, y: h * -0.15, width: w * 0.9, height: h * 0.6))
                context.fill(blob4, with: .color(Color(red: 0.2, green: 0.45, blue: 0.5).opacity(0.7)))
                let blob5 = Path(ellipseIn: CGRect(x: w * 0.15, y: h * 0.5, width: w * 1.0, height: h * 0.65))
                context.fill(blob5, with: .color(Color(red: 0.1, green: 0.4, blue: 0.3).opacity(0.65)))
            }
            .blur(radius: size == .large ? 40 : size == .medium ? 28 : 18)
            blurCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Sunset Ember — 夕焼けのオレンジ×レッド

struct SunsetEmberCard: View, BlurGradientCard {
    let title: String
    let domain: String
    let size: BookCardSize

    var body: some View {
        ZStack {
            Color.blurCardUnderlayer
            Canvas { context, s in
                context.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(red: 0.53, green: 0.41, blue: 0.38)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.0, y: s.height * -0.15, width: s.width * 1.1, height: s.height * 0.8)),
                             with: .color(Color(red: 0.95, green: 0.5, blue: 0.1).opacity(0.8)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.2, y: s.height * 0.2, width: s.width * 1.0, height: s.height * 0.7)),
                             with: .color(Color(red: 0.95, green: 0.85, blue: 0.2).opacity(0.7)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.2, y: s.height * 0.45, width: s.width * 0.9, height: s.height * 0.7)),
                             with: .color(Color(red: 0.6, green: 0.1, blue: 0.2).opacity(0.6)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.25, y: s.height * -0.1, width: s.width * 0.9, height: s.height * 0.55)),
                             with: .color(Color(red: 0.85, green: 0.6, blue: 0.15).opacity(0.65)))
            }
            .blur(radius: size == .large ? 42 : size == .medium ? 29 : 18)
            blurCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Rose Quartz — ピンク×ラベンダー

struct RoseQuartzCard: View, BlurGradientCard {
    let title: String
    let domain: String
    let size: BookCardSize

    var body: some View {
        ZStack {
            Color.blurCardUnderlayer
            Canvas { context, s in
                context.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(red: 0.45, green: 0.3, blue: 0.4)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.1, y: s.height * -0.1, width: s.width * 1.0, height: s.height * 0.7)),
                             with: .color(Color(red: 0.75, green: 0.2, blue: 0.45).opacity(0.8)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.2, y: s.height * 0.2, width: s.width * 0.9, height: s.height * 0.7)),
                             with: .color(Color(red: 0.1, green: 0.45, blue: 0.55).opacity(0.7)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.2, y: s.height * 0.35, width: s.width * 0.9, height: s.height * 0.7)),
                             with: .color(Color(red: 0.8, green: 0.35, blue: 0.5).opacity(0.65)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.25, y: s.height * -0.15, width: s.width * 0.85, height: s.height * 0.55)),
                             with: .color(Color(red: 0.6, green: 0.2, blue: 0.4).opacity(0.7)))
            }
            .blur(radius: size == .large ? 44 : size == .medium ? 31 : 20)
            blurCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Lavender Mist — ラベンダー×ホワイト

struct LavenderMistCard: View, BlurGradientCard {
    let title: String
    let domain: String
    let size: BookCardSize

    var body: some View {
        ZStack {
            Color.blurCardUnderlayer
            Canvas { context, s in
                context.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(red: 0.25, green: 0.2, blue: 0.38)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.1, y: s.height * -0.1, width: s.width * 1.0, height: s.height * 0.7)),
                             with: .color(Color(red: 0.3, green: 0.15, blue: 0.55).opacity(0.85)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.25, y: s.height * 0.25, width: s.width * 1.1, height: s.height * 0.6)),
                             with: .color(Color(red: 0.55, green: 0.2, blue: 0.4).opacity(0.8)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.15, y: s.height * 0.4, width: s.width * 0.9, height: s.height * 0.7)),
                             with: .color(Color(red: 0.45, green: 0.35, blue: 0.7).opacity(0.75)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.3, y: s.height * -0.1, width: s.width * 0.85, height: s.height * 0.5)),
                             with: .color(Color(red: 0.35, green: 0.2, blue: 0.6).opacity(0.75)))
            }
            .blur(radius: size == .large ? 46 : size == .medium ? 32 : 20)
            blurCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Ocean Vivid — ディープブルー×エメラルド×ターコイズ

struct OceanVividCard: View, BlurGradientCard {
    let title: String
    let domain: String
    let size: BookCardSize

    var body: some View {
        ZStack {
            Color.blurCardUnderlayer
            Canvas { context, s in
                context.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(red: 0.02, green: 0.12, blue: 0.3)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.2, y: s.height * -0.1, width: s.width * 1.1, height: s.height * 0.75)),
                             with: .color(Color(red: 0.0, green: 0.3, blue: 0.95).opacity(0.85)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.1, y: s.height * 0.1, width: s.width * 1.0, height: s.height * 0.7)),
                             with: .color(Color(red: 0.0, green: 0.85, blue: 0.6).opacity(0.7)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.05, y: s.height * 0.4, width: s.width * 0.85, height: s.height * 0.65)),
                             with: .color(Color(red: 0.0, green: 0.55, blue: 0.85).opacity(0.65)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.25, y: s.height * 0.5, width: s.width * 0.9, height: s.height * 0.6)),
                             with: .color(Color(red: 0.0, green: 0.75, blue: 0.9).opacity(0.6)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.3, y: s.height * -0.1, width: s.width * 0.85, height: s.height * 0.55)),
                             with: .color(Color(red: 0.1, green: 0.4, blue: 0.8).opacity(0.6)))
            }
            .blur(radius: size == .large ? 42 : size == .medium ? 30 : 19)
            blurCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Arctic Ice — 氷のライトブルー×ホワイト

struct ArcticIceCard: View, BlurGradientCard {
    let title: String
    let domain: String
    let size: BookCardSize

    var body: some View {
        ZStack {
            Color.blurCardUnderlayer
            Canvas { context, s in
                context.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(red: 0.23, green: 0.32, blue: 0.46)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.2, y: s.height * -0.1, width: s.width * 1.1, height: s.height * 0.7)),
                             with: .color(Color(red: 0.24, green: 0.53, blue: 0.75).opacity(0.81)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.1, y: s.height * 0.1, width: s.width * 1.0, height: s.height * 0.7)),
                             with: .color(Color(red: 0.63, green: 0.39, blue: 0.56).opacity(0.75)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.1, y: s.height * 0.35, width: s.width * 0.8, height: s.height * 0.7)),
                             with: .color(Color(red: 0.7, green: 0.8, blue: 0.9).opacity(0.6)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.2, y: s.height * 0.5, width: s.width * 0.95, height: s.height * 0.6)),
                             with: .color(Color(red: 0.23, green: 0.43, blue: 0.7).opacity(0.7)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.35, y: s.height * 0.55, width: s.width * 0.85, height: s.height * 0.55)),
                             with: .color(Color(red: 0.56, green: 0.16, blue: 0.25).opacity(0.65)))
            }
            .blur(radius: size == .large ? 44 : size == .medium ? 31 : 20)
            blurCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Electric Storm — 嵐のイエロー×パープル

struct ElectricStormCard: View, BlurGradientCard {
    let title: String
    let domain: String
    let size: BookCardSize

    var body: some View {
        ZStack {
            Color.blurCardUnderlayer
            Canvas { context, s in
                context.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(red: 0.43, green: 0.40, blue: 0.47)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.1, y: s.height * -0.1, width: s.width * 0.9, height: s.height * 0.6)),
                             with: .color(Color(red: 0.95, green: 0.85, blue: 0.1).opacity(0.7)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.15, y: s.height * 0.1, width: s.width * 1.0, height: s.height * 0.7)),
                             with: .color(Color(red: 0.45, green: 0.1, blue: 0.7).opacity(0.7)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * -0.15, y: s.height * 0.35, width: s.width * 0.9, height: s.height * 0.7)),
                             with: .color(Color(red: 0.7, green: 0.5, blue: 0.1).opacity(0.5)))
                context.fill(Path(ellipseIn: CGRect(x: s.width * 0.3, y: s.height * 0.5, width: s.width * 0.85, height: s.height * 0.6)),
                             with: .color(Color(red: 0.55, green: 0.2, blue: 0.6).opacity(0.55)))
            }
            .blur(radius: size == .large ? 38 : size == .medium ? 27 : 17)
            blurCardText(title: title, domain: domain, size: size)
        }
    }
}

// MARK: - Shared Text Overlay Helpers

/// 白文字のテキストオーバーレイ（暗い背景用）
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

    @ViewBuilder
    func cardView(title: String, domain: String, size: BookCardSize) -> some View {
        switch self {
        case .sunsetEmber: SunsetEmberCard(title: title, domain: domain, size: size)
        case .roseQuartz: RoseQuartzCard(title: title, domain: domain, size: size)
        case .lavenderMist: LavenderMistCard(title: title, domain: domain, size: size)
        case .oceanVivid: OceanVividCard(title: title, domain: domain, size: size)
        case .arcticIce: ArcticIceCard(title: title, domain: domain, size: size)
        case .electricStorm: ElectricStormCard(title: title, domain: domain, size: size)
        }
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
