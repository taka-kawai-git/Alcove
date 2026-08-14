import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @StateObject private var subscriptionVM = SubscriptionViewModel.shared
    @AppStorage(DisplayMode.carouselLarge.storageKey) private var isCarouselLargeEnabled = true
    @AppStorage(DisplayMode.carouselSmall.storageKey) private var isCarouselSmallEnabled = true
    @AppStorage(DisplayMode.list.storageKey) private var isListEnabled = true
    @State private var showCategoryManagement = false
    @State private var showPaywall = false
    @State private var showBlurExporter = false

    private let termsURL = URL(string: "https://anthology-68c49.web.app/terms-of-use/")!
    private let privacyURL = URL(string: "https://anthology-68c49.web.app/privacy-policy/")!

    private var planLabel: LocalizedStringKey {
        guard subscriptionVM.isPremium else { return "Free" }
        switch subscriptionVM.currentPlan {
        case .monthly:  return "Monthly"
        case .annual:   return "Annual"
        case .lifetime: return "Lifetime"
        case .none:     return "Pro"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    settingsRow(
                        title: "Plan",
                        systemImage: "crown.fill",
                        trailingText: planLabel
                    ) {
                        showPaywall = true
                    }
                } footer: {
                    if !subscriptionVM.isPremium {
                        Text("Upgrade to unlock everything.")
                    }
                }

                Section {
                    settingsRow(
                        title: "Categories",
                        systemImage: "folder.badge.plus"
                    ) {
                        showCategoryManagement = true
                    }
                }

                Section {
                    ForEach(DisplayMode.allCases) { mode in
                        displayModeRow(mode)
                    }
                } header: {
                    Text("Display")
                } footer: {
                    Text("Choose which layouts cycle when you tap the toggle button.")
                }

                Section {
                    settingsRow(
                        title: "Terms of Use",
                        systemImage: "doc.text"
                    ) {
                        openURL(termsURL)
                    }
                    settingsRow(
                        title: "Privacy Policy",
                        systemImage: "hand.raised.fill"
                    ) {
                        openURL(privacyURL)
                    }
                }

                #if DEBUG
                Section("Developer") {
                    settingsRow(
                        title: "Export Blur Presets",
                        systemImage: "square.and.arrow.up.on.square"
                    ) {
                        showBlurExporter = true
                    }
                }
                #endif
            }
            .task { await subscriptionVM.refreshStatus() }
            .navigationTitle(Text("Settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Done")
                    }
                }
            }
        }
        .sheet(isPresented: $showCategoryManagement) {
            CategoryManagementView()
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        #if DEBUG
        .sheet(isPresented: $showBlurExporter) {
            BlurPresetExporterView()
        }
        #endif
    }

    private func isEnabled(_ mode: DisplayMode) -> Bool {
        switch mode {
        case .carouselLarge: return isCarouselLargeEnabled
        case .carouselSmall: return isCarouselSmallEnabled
        case .list:          return isListEnabled
        }
    }

    private func setEnabled(_ mode: DisplayMode, _ value: Bool) {
        switch mode {
        case .carouselLarge: isCarouselLargeEnabled = value
        case .carouselSmall: isCarouselSmallEnabled = value
        case .list:          isListEnabled = value
        }
    }

    private func toggleDisplayMode(_ mode: DisplayMode) {
        let currentlyEnabled = isEnabled(mode)
        if currentlyEnabled {
            let otherEnabledCount = DisplayMode.allCases.filter { $0 != mode && isEnabled($0) }.count
            guard otherEnabledCount > 0 else { return }
        }
        setEnabled(mode, !currentlyEnabled)
    }

    private func displayModeRow(_ mode: DisplayMode) -> some View {
        Button {
            toggleDisplayMode(mode)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: mode.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(.systemBackground))
                    .frame(width: 26, height: 26)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Color(UIColor { trait in
                                trait.userInterfaceStyle == .dark
                                    ? UIColor(red: 222/255, green: 222/255, blue: 222/255, alpha: 1)
                                    : UIColor(red: 33/255, green: 33/255, blue: 33/255, alpha: 1)
                            }))
                    )

                Text(mode.title)
                    .foregroundStyle(.primary)

                Spacer()

                if isEnabled(mode) {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.tint)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func settingsRow(
        title: LocalizedStringKey,
        systemImage: String,
        trailingText: LocalizedStringKey? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(.systemBackground))
                    .frame(width: 26, height: 26)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Color(UIColor { trait in
                                trait.userInterfaceStyle == .dark
                                    ? UIColor(red: 222/255, green: 222/255, blue: 222/255, alpha: 1)
                                    : UIColor(red: 33/255, green: 33/255, blue: 33/255, alpha: 1)
                            }))
                    )

                Text(title)
                    .foregroundStyle(.primary)

                Spacer()

                if let trailingText {
                    Text(trailingText)
                        .foregroundStyle(.secondary)
                }

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView()
}
