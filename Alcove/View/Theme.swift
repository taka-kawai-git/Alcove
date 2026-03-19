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
}
