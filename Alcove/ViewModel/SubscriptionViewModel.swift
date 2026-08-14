import SwiftUI
import RevenueCat

// MARK: - Plan Type

enum PlanType: Hashable {
    case monthly, annual, lifetime

    /// Higher tier = より上位のプラン
    var tier: Int {
        switch self {
        case .monthly:  return 1
        case .annual:   return 2
        case .lifetime: return 3
        }
    }
}

// MARK: - Product ID
// TODO: Replace with actual product ID from App Store Connect / RevenueCat dashboard
private let kPremiumEntitlementID = "Anthology Pro"
private let kMonthlyProductID    = "com.gmail.dev.apps.taka.Alcove.monthly"
private let kAnnualProductID     = "com.gmail.dev.apps.taka.Alcove.yearly"
private let kLifetimeProductID   = "com.gmail.dev.apps.taka.Alcove.lifetime"

@MainActor
class SubscriptionViewModel: ObservableObject {
    static let shared = SubscriptionViewModel()

    @Published var isPremium: Bool = false
    /// 現在加入中のプラン（未加入の場合は nil）
    @Published var currentPlan: PlanType? = nil
    @Published var monthlyPackage: Package?
    @Published var annualPackage: Package?
    @Published var lifetimePackage: Package?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private init() {}

    /// 現在の課金状態に基づく機能ゲート
    var entitlements: Entitlements {
        Entitlements(isPremium: isPremium)
    }

    /// 指定プランを購入できるか（同tier以下は不可）
    func canPurchase(_ plan: PlanType) -> Bool {
        guard let current = currentPlan else { return true }
        return plan.tier > current.tier
    }

    // MARK: - Public API

    func refreshStatus() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            updateStatus(from: info)
        } catch {
            isPremium = false
            currentPlan = nil
        }
    }

    func loadOfferings() async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        do {
            async let offeringsTask = Purchases.shared.offerings()
            async let infoTask = Purchases.shared.customerInfo()
            let (offerings, info) = try await (offeringsTask, infoTask)
            let packages = offerings.current?.availablePackages ?? []
            monthlyPackage  = packages.first { $0.storeProduct.productIdentifier == kMonthlyProductID }
            annualPackage   = packages.first { $0.storeProduct.productIdentifier == kAnnualProductID }
            lifetimePackage = packages.first { $0.storeProduct.productIdentifier == kLifetimeProductID }
            updateStatus(from: info)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func purchase(_ package: Package) async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        do {
            let result = try await Purchases.shared.purchase(package: package)
            if result.userCancelled { return }
            updateStatus(from: result.customerInfo)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func restore() async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        do {
            let info = try await Purchases.shared.restorePurchases()
            updateStatus(from: info)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Private

    private func updateStatus(from info: CustomerInfo) {
        print("🔍 activeSubscriptions: \(info.activeSubscriptions)")
        print("🔍 allPurchasedProductIdentifiers: \(info.allPurchasedProductIdentifiers)")
        print("🔍 entitlements: \(info.entitlements.all.map { ($0.key, $0.value.isActive, $0.value.productIdentifier) })")
        isPremium = info.entitlements[kPremiumEntitlementID]?.isActive == true
        guard isPremium else { currentPlan = nil; return }
        let nonSubIDs = Set(info.nonSubscriptionTransactions.map(\.productIdentifier))
        if nonSubIDs.contains(kLifetimeProductID) {
            currentPlan = .lifetime
        } else if info.activeSubscriptions.contains(kAnnualProductID) {
            currentPlan = .annual
        } else if info.activeSubscriptions.contains(kMonthlyProductID) {
            currentPlan = .monthly
        } else {
            currentPlan = nil
        }
    }
}
