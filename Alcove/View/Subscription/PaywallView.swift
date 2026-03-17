import SwiftUI
import RevenueCat

private enum PlanType: Hashable {
    case monthly, annual, lifetime
}

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm = SubscriptionViewModel.shared
    @State private var selectedPlan: PlanType = .annual

    private var headerFontName: String {
        let langCode = Locale.current.language.languageCode?.identifier
        switch langCode {
        case "ja": return "HiraMinProN-W6"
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
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {

                        // MARK: - Header
                        GeometryReader { geo in
                            let safeTop = geo.safeAreaInsets.top
                            ZStack(alignment: .bottomLeading) {
                                Image("paywall_header")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: geo.size.width, height: 260 + safeTop)
                                    .clipped()

                                Text("Unlock unlimited\ncategories with\nAnthology Pro")
                                    .font(.custom(headerFontName, size: 28))
                                    .lineSpacing(4)
                                    .foregroundStyle(.white)
                                    .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                                    .padding(.horizontal, 24)
                                    .padding(.bottom, 24)
                            }
                        }
                        .frame(height: 260)
                        .clipped()
                        .ignoresSafeArea(edges: .top)

                        // MARK: - Feature List
                        VStack(alignment: .leading, spacing: 14) {
                            featureRow("Unlimited categories", icon: "folder.fill")
                            featureRow("More design templates", icon: "paintpalette.fill")
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 8)

                        // MARK: - Plan Selection
                        VStack(spacing: 12) {
                            if vm.monthlyPackage != nil {
                                PlanCard(
                                    label: "Monthly",
                                    price: vm.monthlyPackage!.localizedPriceString,
                                    isSelected: selectedPlan == .monthly
                                ) {
                                    selectedPlan = .monthly
                                }
                            }

                            if vm.annualPackage != nil {
                                PlanCard(
                                    label: "Annual",
                                    price: vm.annualPackage!.localizedPriceString,
                                    badge: "Save 20%",
                                    isSelected: selectedPlan == .annual
                                ) {
                                    selectedPlan = .annual
                                }
                            }

                            if vm.lifetimePackage != nil {
                                PlanCard(
                                    label: "Lifetime",
                                    price: vm.lifetimePackage!.localizedPriceString,
                                    isSelected: selectedPlan == .lifetime
                                ) {
                                    selectedPlan = .lifetime
                                }
                            }
                        }
                        .padding(.horizontal, 24)

                        // MARK: - Purchase Button
                        Button {
                            guard let pkg = selectedPackage else { return }
                            Task { await vm.purchase(pkg) }
                        } label: {
                            Text("Subscribe Now")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [Color(red: 0.45, green: 0.35, blue: 0.65), Color(red: 0.35, green: 0.25, blue: 0.55)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .padding(.horizontal, 24)
                        .disabled(selectedPackage == nil)

                        // MARK: - Restore
                        Button("Restore Purchases") {
                            Task { await vm.restore() }
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                        if let error = vm.errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                                .padding(.horizontal, 24)
                        }

                        // MARK: - Legal
                        HStack(spacing: 16) {
                            Link("Terms of Use", destination: URL(string: "https://example.com/terms")!)
                            Link("Privacy Policy", destination: URL(string: "https://example.com/privacy")!)
                        }
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 32)
                    }
                }

                if vm.isLoading {
                    Color.black.opacity(0.3).ignoresSafeArea()
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.3)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.primary)
                    }
                }
            }
            .task {
                await vm.loadOfferings()
            }
            .onChange(of: vm.isPremium) { _, isPremium in
                if isPremium { dismiss() }
            }
        }
    }

    // MARK: - Subviews

    private func featureRow(_ text: LocalizedStringKey, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color(red: 0.45, green: 0.35, blue: 0.65))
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
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                // Selection indicator
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color(red: 0.45, green: 0.35, blue: 0.65) : .secondary)
                    .font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(label)
                            .font(.headline)

                        if let badge {
                            Text(badge)
                                .font(.caption2.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color(red: 0.45, green: 0.35, blue: 0.65), Color(red: 0.35, green: 0.25, blue: 0.55)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                )
                        }
                    }
                }

                Spacer()

                Text(price)
                    .font(.headline)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(
                                isSelected ? Color(red: 0.45, green: 0.35, blue: 0.65) : Color.white.opacity(0.2),
                                lineWidth: isSelected ? 2 : 0.5
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PaywallView()
}