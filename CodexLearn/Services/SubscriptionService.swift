import Foundation
import StoreKit
import SwiftData

/// Manages in-app subscriptions and entitlement verification via StoreKit 2.
final class SubscriptionService: ObservableObject {

    static let shared = SubscriptionService()

    @Published var products: [Product] = []
    @Published var purchasedSubscription: Product?
    @Published var subscriptionStatus: SubscriptionStatus = .free
    @Published var isLoading = false

    private let productIDs: Set<String> = [
        "com.codexlearn.pro.monthly",
        "com.codexlearn.premium.monthly",
        "com.codexlearn.pro.yearly",
        "com.codexlearn.premium.yearly"
    ]

    private var transactionListener: Task<Void, Error>?

    private init() {
        transactionListener = listenForTransactions()
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Product Loading

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }

        do {
            products = try await Product.products(for: productIDs)
                .sorted { $0.price < $1.price }
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await updateSubscriptionStatus()
            await transaction.finish()
            return transaction
        case .userCancelled:
            return nil
        case .pending:
            return nil
        @unknown default:
            return nil
        }
    }

    // MARK: - Restore Purchases

    func restorePurchases() async {
        try? await AppStore.sync()
        await updateSubscriptionStatus()
    }

    // MARK: - Subscription Status

    func updateSubscriptionStatus() async {
        var highestTier: SubscriptionTier = .free
        var activeTransaction: StoreKit.Transaction?

        for await result in Transaction.currentEntitlements {
            guard let transaction = try? checkVerified(result) else { continue }

            if transaction.productID.contains("premium") {
                highestTier = .premium
                activeTransaction = transaction
            } else if transaction.productID.contains("pro") && highestTier != .premium {
                highestTier = .pro
                activeTransaction = transaction
            }
        }

        await MainActor.run {
            subscriptionStatus = SubscriptionStatus(
                tier: highestTier,
                isActive: highestTier != .free,
                expiresAt: activeTransaction?.expirationDate,
                autoRenewing: activeTransaction?.revocationDate == nil
            )
        }
    }

    func applySubscriptionToUser(_ user: User, modelContext: ModelContext) {
        user.subscriptionTier = subscriptionStatus.tier
        try? modelContext.save()
    }

    // MARK: - Access Control

    func canAccessPath(difficulty: PathDifficulty, user: User) -> Bool {
        switch difficulty {
        case .beginner:
            return true
        case .intermediate, .expert:
            return user.subscriptionTier != .free || user.hasDailyCreditAvailable
        }
    }

    func consumeDailyCredit(for user: User, modelContext: ModelContext) {
        guard user.subscriptionTier == .free else { return }
        user.dailyCreditLastUsed = Date()
        user.dailyCreditUsedCount += 1
        try? modelContext.save()
    }

    func resetDailyCreditIfNeeded(for user: User, modelContext: ModelContext) {
        guard let lastUsed = user.dailyCreditLastUsed,
              !Calendar.current.isDateInToday(lastUsed) else { return }
        user.dailyCreditUsedCount = 0
        try? modelContext.save()
    }

    // MARK: - Transaction Listener

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                guard let transaction = try? self.checkVerified(result) else { continue }
                await self.updateSubscriptionStatus()
                await transaction.finish()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw SubscriptionError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}

enum SubscriptionError: LocalizedError {
    case failedVerification
    case purchaseFailed(String)

    var errorDescription: String? {
        switch self {
        case .failedVerification: return "Transaction verification failed."
        case .purchaseFailed(let msg): return "Purchase failed: \(msg)"
        }
    }
}
