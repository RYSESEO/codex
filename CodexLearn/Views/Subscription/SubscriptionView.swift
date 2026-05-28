import SwiftUI
import StoreKit
import SwiftData

struct SubscriptionView: View {
    let user: User
    @Bindable var viewModel: SubscriptionViewModel
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    currentPlanSection
                    plansSection
                    restoreButton
                }
                .padding()
            }
            .navigationTitle("Subscription")
            .task { await viewModel.loadProducts() }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage)
            }
            .alert("Success!", isPresented: $viewModel.showSuccessAlert) {
                Button("OK") {}
            } message: {
                Text("Your subscription is now active. Enjoy unlimited learning!")
            }
        }
    }

    // MARK: - Current Plan

    private var currentPlanSection: some View {
        VStack(spacing: 12) {
            Text("Current Plan")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(user.subscriptionTier.displayName)
                .font(.largeTitle.bold())
                .foregroundStyle(.accent)

            if user.subscriptionTier == .free {
                freeUserInfo
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.accent.opacity(0.05))
        )
    }

    private var freeUserInfo: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "info.circle")
                    .foregroundStyle(.blue)
                Text("Free plan includes:")
                    .font(.caption.bold())
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("• 1 active topic")
                Text("• Beginner path always unlocked")
                Text("• 1 intermediate/expert credit per day")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Plans

    private var plansSection: some View {
        VStack(spacing: 16) {
            PlanCard(
                tier: .pro,
                isCurrentPlan: user.subscriptionTier == .pro,
                onSelect: { product in
                    Task {
                        await viewModel.purchase(product, user: user, modelContext: modelContext)
                    }
                },
                matchingProduct: viewModel.products.first { $0.id.contains("pro") }
            )

            PlanCard(
                tier: .premium,
                isCurrentPlan: user.subscriptionTier == .premium,
                onSelect: { product in
                    Task {
                        await viewModel.purchase(product, user: user, modelContext: modelContext)
                    }
                },
                matchingProduct: viewModel.products.first { $0.id.contains("premium") }
            )
        }
    }

    // MARK: - Restore

    private var restoreButton: some View {
        Button {
            Task {
                await viewModel.restorePurchases(user: user, modelContext: modelContext)
            }
        } label: {
            Text("Restore Purchases")
                .font(.subheadline)
                .foregroundStyle(.accent)
        }
    }
}

private struct PlanCard: View {
    let tier: SubscriptionTier
    let isCurrentPlan: Bool
    let onSelect: (Product) -> Void
    let matchingProduct: Product?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(tier.displayName)
                        .font(.title2.bold())
                    Text(tier.monthlyPrice)
                        .font(.headline)
                        .foregroundStyle(.accent)
                }

                Spacer()

                if isCurrentPlan {
                    Text("Current")
                        .font(.caption.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(.green.opacity(0.2)))
                        .foregroundStyle(.green)
                }
            }

            ForEach(tier.features, id: \.self) { feature in
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                    Text(feature)
                        .font(.subheadline)
                }
            }

            if !isCurrentPlan, let product = matchingProduct {
                Button {
                    onSelect(product)
                } label: {
                    Text("Subscribe")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.accent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isCurrentPlan ? Color.green.opacity(0.3) : .quaternary)
        )
    }
}
