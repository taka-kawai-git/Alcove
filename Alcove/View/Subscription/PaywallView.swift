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
        case "ja": return "NotoSansKannada-Bold"
        case "zh": return "STSongti-SC-Bold"
        default:   return "Rockwell-Bold"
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
            VStack(spacing: 0) {
                // MARK: - Header
                headerSection

                // MARK: - Content
                VStack(spacing: 14) {
                    // Feature List
                    VStack(alignment: .leading, spacing: 10) {
                        featureRow("Unlimited categories", icon: "checkmark")
                        featureRow("More design templates", icon: "checkmark")
                        featureRow("xxxxx", icon: "checkmark")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 40)
                    .padding(.top, -22)
                    .padding(.bottom, 8)

                    // Plan Selection
                    VStack(spacing: 14) {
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
                    .padding(.bottom, 2)

                    // Purchase Button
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
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal, 24)
                    .disabled(selectedPackage == nil)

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
                        Link("Terms of Use", destination: URL(string: "https://example.com/terms")!)
                        Link("Privacy Policy", destination: URL(string: "https://example.com/privacy")!)
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }
                .frame(maxHeight: .infinity)
            }
            .background(Color.paywallBackground)
            .ignoresSafeArea(edges: .top)
            .overlay {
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
                    .tint(.primary)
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

    // MARK: - Header

    private var headerSection: some View {
        ZStack(alignment: .bottomLeading) {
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
                    .init(color: Color.paywallBackground.opacity(0), location: 0.3),
                    .init(color: Color.paywallBackground.opacity(0.3), location: 0.55),
                    .init(color: Color.paywallBackground.opacity(0.7), location: 0.75),
                    .init(color: Color.paywallBackground, location: 0.9)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // Text positioned in the fade area
            Text("Unlock unlimited\ncategories with\nAnthology Pro")
                .font(.custom(headerFontName, size: 28))
                .lineSpacing(4)
                .foregroundStyle(.primary)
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
            Image(systemName: icon)
                .fontWeight(.bold)
                .foregroundStyle(.green)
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
                                isSelected ? Color(red: 0.45, green: 0.35, blue: 0.65) : Color.primary.opacity(0.15),
                                lineWidth: isSelected ? 2 : 1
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