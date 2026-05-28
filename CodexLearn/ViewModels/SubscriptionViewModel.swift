import Foundation
import SwiftUI
import StoreKit
import SwiftData

@Observable
final class SubscriptionViewModel {
    var isLoading = false
    var showError = false
    var errorMessage = ""
    var showSuccessAlert = false
    var selectedProduct: Product?

    private let subscriptionService = SubscriptionService.shared

    var products: [Product] {
        subscriptionService.products
    }

    var currentTier: SubscriptionTier {
        subscriptionService.subscriptionStatus.tier
    }

    var subscriptionStatus: SubscriptionStatus {
        subscriptionService.subscriptionStatus
    }

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        await subscriptionService.loadProducts()
    }

    func purchase(_ product: Product, user: User, modelContext: ModelContext) async {
        isLoading = true
        defer { isLoading = false }

        do {
            if let _ = try await subscriptionService.purchase(product) {
                subscriptionService.applySubscriptionToUser(user, modelContext: modelContext)
                unlockPathsForUser(user, modelContext: modelContext)
                showSuccessAlert = true
            }
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func restorePurchases(user: User, modelContext: ModelContext) async {
        isLoading = true
        defer { isLoading = false }

        await subscriptionService.restorePurchases()
        subscriptionService.applySubscriptionToUser(user, modelContext: modelContext)
        unlockPathsForUser(user, modelContext: modelContext)
    }

    private func unlockPathsForUser(_ user: User, modelContext: ModelContext) {
        guard user.subscriptionTier != .free else { return }
        for topic in user.topics {
            for path in topic.learningPaths {
                path.isLocked = false
            }
        }
        try? modelContext.save()
    }
}
