import SwiftUI

extension Color {
    static let appBackground = Color(.secondarySystemGroupedBackground)
    // static let appBackground = Color(
    //     UIColor { trait in
    //         trait.userInterfaceStyle == .dark
    //             ? UIColor(red: 0.1, green: 0.12, blue: 0.18, alpha: 1)
    //             : UIColor(red: 0.91, green: 0.94, blue: 0.98, alpha: 1)
//        }
//    )
    static let previewBackground = Color(
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.1, green: 0.12, blue: 0.18, alpha: 1)
                : UIColor(red: 0.91, green: 0.94, blue: 0.98, alpha: 1)
        }
    )
    static let paywallBackground = Color(
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? .black
                : .white
        }
    )
    static let blurCardUnderlayer = Color(red: 0.3, green: 0.3, blue: 0.3)

    // MARK: - Accent / CTA Theme Color
    // ここの2色を変えるとTutorial・Paywallのボタン色が一括で変わります
    // Blue (preserved for future use)
    // static let themeAccentLight = Color(red: 0.20, green: 0.45, blue: 0.85)
    // static let themeAccentDark  = Color(red: 0.15, green: 0.35, blue: 0.75)
    // static let themeAccentDisabled = Color(red: 0.12, green: 0.20, blue: 0.40)

    // Purple (vivid accent)
    static let themeAccentLight = Color(red: 0.55, green: 0.22, blue: 0.90)
    static let themeAccentDark  = Color(red: 0.45, green: 0.15, blue: 0.80)
    static let themeAccentDisabled = Color(red: 0.25, green: 0.10, blue: 0.40)

    static let themeAccentForeground = Color.white

    static let themeAccentGradient = LinearGradient(
        colors: [Color.themeAccentLight, Color.themeAccentDark],
        startPoint: .leading,
        endPoint: .trailing
    )
}
