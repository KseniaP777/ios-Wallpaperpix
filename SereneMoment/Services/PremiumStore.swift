import Foundation
import StoreKit

/// Real subscription handling via **StoreKit 2**.
///
/// Serene Moment Premium is a single subscription group with two options —
/// Monthly and Yearly (7-day free trial). The source of truth for `isPremium`
/// is Apple's `Transaction.currentEntitlements`, never a local flag.
///
/// Local testing: the bundled `Configuration.storekit` file lets purchases,
/// the free trial, and expiry all be exercised in the Simulator (via the
/// shared scheme's StoreKit configuration) with no App Store Connect setup.
@Observable
@MainActor
final class PremiumStore {
    /// Product identifiers — must match App Store Connect and the .storekit file.
    enum ProductID {
        static let monthly = "com.ksenia.serenemoment.premium.monthly"
        static let yearly  = "com.ksenia.serenemoment.premium.yearly"
        static let all = [yearly, monthly]   // yearly first = highlighted
    }

    private(set) var products: [Product] = []
    private(set) var isPremium = false
    private(set) var isLoadingProducts = false
    private(set) var purchaseInFlight = false

    nonisolated(unsafe) private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = listenForTransactions()
        Task {
            await loadProducts()
            await refreshEntitlements()
        }
    }

    deinit { updatesTask?.cancel() }

    // MARK: - Products

    func loadProducts() async {
        isLoadingProducts = true
        defer { isLoadingProducts = false }
        do {
            let loaded = try await Product.products(for: ProductID.all)
            products = ProductID.all.compactMap { id in loaded.first { $0.id == id } }
        } catch {
            products = []
        }
    }

    func product(id: String) -> Product? { products.first { $0.id == id } }

    // MARK: - Purchase / restore

    @discardableResult
    func purchase(_ product: Product) async -> Bool {
        purchaseInFlight = true
        defer { purchaseInFlight = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else { return false }
                await transaction.finish()
                await refreshEntitlements()
                return isPremium
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            return false
        }
    }

    func restore() async {
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    // MARK: - Entitlements (source of truth)

    func refreshEntitlements() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if transaction.productType == .autoRenewable,
               ProductID.all.contains(transaction.productID),
               transaction.revocationDate == nil {
                active = true
            }
        }
        isPremium = active
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task { [weak self] in
            for await update in Transaction.updates {
                guard let self else { return }
                if case .verified(let transaction) = update {
                    await transaction.finish()
                }
                await self.refreshEntitlements()
            }
        }
    }

    // MARK: - Display helpers

    /// "$19.99 / year", built from the real product.
    func priceLabel(for product: Product) -> String {
        guard let period = product.subscription?.subscriptionPeriod else { return product.displayPrice }
        return "\(product.displayPrice) / \(period.unitLabel)"
    }

    /// "7 days free" when an introductory free trial is offered.
    func trialLabel(for product: Product) -> String? {
        guard let offer = product.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial else { return nil }
        return "\(offer.period.value) \(offer.period.unit.calendarLabel(offer.period.value)) free"
    }
}

// MARK: - Period formatting

extension Product.SubscriptionPeriod {
    var unitLabel: String {
        switch unit {
        case .day:   return value > 1 ? "\(value) days" : "day"
        case .week:  return value > 1 ? "\(value) weeks" : "week"
        case .month: return value > 1 ? "\(value) months" : "month"
        case .year:  return value > 1 ? "\(value) years" : "year"
        @unknown default: return "period"
        }
    }
}

extension Product.SubscriptionPeriod.Unit {
    func calendarLabel(_ value: Int) -> String {
        switch self {
        case .day:   return value > 1 ? "days" : "day"
        case .week:  return value > 1 ? "weeks" : "week"
        case .month: return value > 1 ? "months" : "month"
        case .year:  return value > 1 ? "years" : "year"
        @unknown default: return ""
        }
    }
}
