import SwiftUI

enum DisplayMode: String, CaseIterable, Identifiable {
    case carouselLarge
    case carouselSmall
    case list

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .carouselLarge: return "square.stack"
        case .carouselSmall: return "square.grid.2x2"
        case .list: return "list.bullet"
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .carouselLarge: return "Carousel (Large)"
        case .carouselSmall: return "Carousel (Small)"
        case .list: return "List"
        }
    }

    var storageKey: String {
        switch self {
        case .carouselLarge: return "displayModeCarouselLargeEnabled"
        case .carouselSmall: return "displayModeCarouselSmallEnabled"
        case .list:          return "displayModeListEnabled"
        }
    }
}