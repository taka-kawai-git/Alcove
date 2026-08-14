import SwiftUI
import RevenueCat

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm = SubscriptionViewModel.shared
    @State private var selectedPlan: PlanType = .annual

    private var headerFontName: String {
        let langCode = Locale.current.language.languageCode?.identifier
        switch langCode {
        case "ja": return "NotoSansKannada-Bold"
        case "zh": return "STSongti-SC-Bold"
        default:   return "HoeflerText-Black"
        }
    }

    private var selectedPackage: Package? {
        switch selectedPlan {
        case .monthly:  vm.monthlyPackage
        case .annual:   vm.annualPackage
        case .lifetime: vm.lifetimePackage
        }
    }

    var body: some View {
        NavigationStack {
            // 端末設定に戻したい場合は下の .preferredColorScheme(.dark) を削除してください
            VStack(spacing: 0) {
                // MARK: - Header
                headerSection

                // MARK: - Content
                VStack(spacing: 28) {
                    // Feature List
                    VStack(alignment: .leading, spacing: 10) {
                        featureRow("Unlimited categories", icon: "checkmark")
                        featureRow("More design templates", icon: "checkmark")
                        featureRow("and more (coming soon)", icon: "checkmark")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 40)

                    // Plan Selection
                    VStack(spacing: 14) {
                        if vm.monthlyPackage != nil {
                            PlanCard(
                                label: "Monthly",
                                price: vm.monthlyPackage!.localizedPriceString,
                                badge: vm.currentPlan == .monthly ? "Current Plan" : nil,
                                isCurrentPlan: vm.currentPlan == .monthly,
                                isSelected: selectedPlan == .monthly,
                                isDisabled: !vm.canPurchase(.monthly)
                            ) {
                                selectedPlan = .monthly
                            }
                        }

                        if vm.annualPackage != nil {
                            PlanCard(
                                label: "Annual",
                                price: vm.annualPackage!.localizedPriceString,
                                badge: vm.currentPlan == .annual ? "Current Plan" : "Save 20%",
                                isCurrentPlan: vm.currentPlan == .annual,
                                isSelected: selectedPlan == .annual,
                                isDisabled: !vm.canPurchase(.annual)
                            ) {
                                selectedPlan = .annual
                            }
                        }

                        if vm.lifetimePackage != nil {
                            PlanCard(
                                label: "Lifetime",
                                price: vm.lifetimePackage!.localizedPriceString,
                                badge: vm.currentPlan == .lifetime ? "Current Plan" : nil,
                                isCurrentPlan: vm.currentPlan == .lifetime,
                                isSelected: selectedPlan == .lifetime,
                                isDisabled: !vm.canPurchase(.lifetime)
                            ) {
                                selectedPlan = .lifetime
                            }
                        }
                    }
                    .padding(.horizontal, 24)

                    // Purchase Button + loading overlay (badges remain above this layer)
                    ZStack {
                        VStack(spacing: 14) {
                            Button {
                                guard let pkg = selectedPackage else { return }
                                Task { await vm.purchase(pkg) }
                            } label: {
                                Text(vm.currentPlan == .lifetime
                                     ? String(localized: "買い切りプランで購入済み")
                                     : vm.currentPlan == nil
                                         ? (selectedPlan == .lifetime
                                            ? String(localized: "購入する")
                                            : String(localized: "7日間無料で始める"))
                                         : String(localized: "プランをアップデートする"))
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        vm.currentPlan == .lifetime
                                            ? AnyShapeStyle(Color.themeAccentDisabled)
                                            : AnyShapeStyle(Color.themeAccentGradient)
                                    )
                                    .clipShape(Capsule())
                            }
                            .padding(.horizontal, 24)
                            .disabled(vm.currentPlan == .lifetime || selectedPackage == nil || !vm.canPurchase(selectedPlan))

                            if let error = vm.errorMessage {
                                Text(error)
                                    .font(.caption)
                                    .foregroundStyle(.red)
                                    .padding(.horizontal, 24)
                            }

                            // Restore & Legal
                            HStack(spacing: 16) {
                                Button("Restore") {
                                    Task { await vm.restore() }
                                }
                                Link("Terms of Use", destination: URL(string: "https://anthology-68c49.web.app/terms-of-use/")!)
                                Link("Privacy Policy", destination: URL(string: "https://anthology-68c49.web.app/privacy-policy/")!)
                            }
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                            #if DEBUG
                            Button("🧪 Reset RC Identity") {
                                Task {
                                    let newID = "debug-\(UUID().uuidString)"
                                    do {
                                        let (_, _) = try await Purchases.shared.logIn(newID)
                                        await vm.refreshStatus()
                                        await vm.loadOfferings()
                                    } catch {
                                        print("RC logIn error: \(error)")
                                    }
                                }
                            }
                            .font(.caption2)
                            .foregroundStyle(.orange)
                            #endif
                        }

                        if vm.isLoading {
                            Color.black.opacity(0.3)
                                .ignoresSafeArea()
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(1.3)
                        }
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
            .background(Color.paywallBackground)
            .ignoresSafeArea(edges: .top)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.primary)
                    }
                    .tint(.primary)
                }
            }
            .task {
                await vm.loadOfferings()
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var headerSection: some View {
        ZStack(alignment: .bottom) {
            GeometryReader { geo in
                Image("DiagnalHome")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }

            // Gradient fade: transparent at top → paywallBackground at bottom
            LinearGradient(
                stops: [
                    .init(color: Color.paywallBackground.opacity(0), location: 0),
                    .init(color: Color.paywallBackground.opacity(0.2), location: 0.12),
                    .init(color: Color.paywallBackground.opacity(0.5), location: 0.3),
                    .init(color: Color.paywallBackground.opacity(0.7), location: 0.6),
                    // .init(color: Color.paywallBackground.opacity(0.8), location: 0.9),
                    .init(color: Color.paywallBackground, location: 0.95)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // Text positioned in the fade area
            Text("Unlock unlimited\ncategories with\nAnthology Pro")
                .font(.custom(headerFontName, size: 36))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 300)
        .clipped()
    }

    // MARK: - Subviews

    private func featureRow(_ text: LocalizedStringKey, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark")
                .fontWeight(.bold)
                .foregroundStyle(Color.themeAccentLight)
                .frame(width: 24)
            Text(text)
                .font(.body)
        }
    }
}

// MARK: - Plan Card

private struct PlanCard: View {
    let label: LocalizedStringKey
    let price: String
    var badge: LocalizedStringKey? = nil
    var isCurrentPlan: Bool = false
    let isSelected: Bool
    var isDisabled: Bool = false
    let action: () -> Void

    private var accentColor: Color { Color.themeAccentLight }

    /// 通貨記号を小さく、数字部分を大きく表示
    private var priceLabel: Text {
        let digits = CharacterSet.decimalDigits.union(CharacterSet(charactersIn: ".,"))
        if let firstDigit = price.unicodeScalars.firstIndex(where: { digits.contains($0) }), firstDigit > price.startIndex {
            let symbol = String(price[price.startIndex..<firstDigit])
            let amount = String(price[firstDigit...])
            return Text(symbol).font(.caption) + Text(amount).font(.headline)
        }
        return Text(price).font(.headline)
    }

    var body: some View {
        Button(action: action) {
            HStack {
                // Selection indicator
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isDisabled ? Color.secondary.opacity(0.4) : (isSelected ? accentColor : .secondary))
                    .font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(label)
                            .font(.headline)
                            .foregroundStyle(isDisabled ? Color.secondary.opacity(0.4) : .primary)

                        if let badge {
                            Text(badge)
                                .font(.caption2.bold())
                                .foregroundStyle(Color.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(
                                            isDisabled
                                            ? Color.secondary.opacity(0.3)
                                            : Color.themeAccentLight
                                        )
                                )
                        }
                    }
                }

                Spacer()

                priceLabel
                    .foregroundStyle(isDisabled ? Color.secondary.opacity(0.4) : .primary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(
                                isDisabled ? Color.primary.opacity(0.08) : (isSelected || isCurrentPlan ? Color.themeAccentLight : Color.primary.opacity(0.15)),
                                lineWidth: (isCurrentPlan || isSelected) ? 2 : 1
                            )
                    )
            )
            .opacity(isDisabled && !isCurrentPlan ? 0.6 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}

#Preview {
    PaywallView()
}