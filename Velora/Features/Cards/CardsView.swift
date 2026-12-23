//
//  CardsView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct CardsView: View {

    @Binding var cards: [BankCard]

    let transactions: [BankTransaction]
    let onCardFreeze: (UUID) -> Void

    @State private var selectedIndex = 0
    @State private var selectedTransaction: BankTransaction?

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    // MARK: - Selected Card

    private var selectedCard: BankCard? {

        guard cards.indices.contains(selectedIndex) else {
            return nil
        }

        return cards[selectedIndex]
    }

    // MARK: - Card Transactions

    private var cardTransactions: [BankTransaction] {

        guard let selectedCard else {
            return []
        }

        return transactions
            .filter {
                $0.cardStyle == selectedCard.style
            }
            .sorted {
                $0.date > $1.date
            }
    }

    // MARK: - Card Spending

    private var totalSpent: Decimal {

        cardTransactions
            .filter {
                $0.direction == .outgoing
            }
            .reduce(Decimal.zero) {
                $0 + Decimal($1.amountInCents)
            } / 100
    }

    // MARK: - Main Body

    var body: some View {

        ZStack {

            AmbientBackground()

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    header

                    CardWalletView(
                        cards: cards,
                        selectedIndex: $selectedIndex
                    )

                    if let selectedCard {

                        cardSummary(card: selectedCard)

                        securitySection(card: selectedCard)

                        cardInformation(card: selectedCard)

                        activitySection
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .sheet(item: $selectedTransaction) { transaction in

            TransactionDetailView(transaction: transaction)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Cards")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(AppColors.primaryText)

            Text("Manage your premium collection.")
                .font(.system(size: 14))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.5)
                )
        }
    }

    // MARK: - Card Summary

    private func cardSummary(
        card: BankCard
    ) -> some View {

        HStack(spacing: 12) {

            VStack(alignment: .leading, spacing: 10) {

                Image(systemName: "arrow.up.right")
                    .foregroundStyle(AppColors.lavender)

                Text("Card spending")
                    .font(.system(size: 12))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.5)
                    )

                Text(
                    totalSpent.formatted(
                        .currency(code: "USD")
                    )
                )
                .font(.system(size: 23, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(AppColors.primaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .modifier(CardManagementPanel())

            VStack(alignment: .leading, spacing: 10) {

                Image(
                    systemName: card.isFrozen
                        ? "snowflake"
                        : "checkmark.shield.fill"
                )
                .foregroundStyle(
                    card.isFrozen
                        ? Color.cyan
                        : AppColors.positive
                )

                Text("Card status")
                    .font(.system(size: 12))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.5)
                    )

                Text(card.isFrozen ? "Frozen" : "Active")
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(
                        card.isFrozen
                            ? Color.cyan
                            : AppColors.positive
                    )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .modifier(CardManagementPanel())
        }
    }

    // MARK: - Card Security

    private func securitySection(
        card: BankCard
    ) -> some View {

        VStack(alignment: .leading, spacing: 14) {

            sectionTitle("Card security")

            HStack(spacing: 14) {

                Image(systemName: "snowflake")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.cyan)
                    .frame(width: 44, height: 44)
                    .background {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.cyan.opacity(0.10))
                    }

                VStack(alignment: .leading, spacing: 5) {

                    Text("Freeze card")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(AppColors.primaryText)

                    Text("Disable outgoing payments")
                        .font(.system(size: 11))
                        .foregroundStyle(
                            AppColors.primaryText.opacity(0.5)
                        )
                }

                Spacer(minLength: 4)

                Toggle(
                    "Freeze card",
                    isOn: freezeBinding
                )
                .labelsHidden()
                .tint(AppColors.violet)
            }
            .padding(16)
            .modifier(CardManagementPanel())
        }
    }

    // MARK: - Freeze Binding

    private var freezeBinding: Binding<Bool> {

        Binding(

            get: {
                selectedCard?.isFrozen ?? false
            },

            set: { newValue in

                guard let selectedCard,
                      selectedCard.isFrozen != newValue
                else {
                    return
                }

                withAnimation(
                    reduceMotion
                        ? nil
                        : .easeInOut(duration: 0.35)
                ) {
                    onCardFreeze(selectedCard.id)
                }
            }
        )
    }

    // MARK: - Card Information

    private func cardInformation(
        card: BankCard
    ) -> some View {

        VStack(alignment: .leading, spacing: 14) {

            sectionTitle("Card information")

            VStack(spacing: 16) {

                LabeledContent(
                    "Card type",
                    value: card.cardName
                )

                Divider()

                LabeledContent(
                    "Card number",
                    value: "•••• \(card.lastFourDigits)"
                )

                Divider()

                LabeledContent(
                    "Cardholder",
                    value: card.cardholder
                )

                Divider()

                LabeledContent(
                    "Expiration",
                    value: card.expirationDate
                )
            }
            .font(.system(size: 13))
            .foregroundStyle(AppColors.primaryText)
            .padding(18)
            .modifier(CardManagementPanel())
        }
    }

    // MARK: - Individual Card Activity

    private var activitySection: some View {

        VStack(alignment: .leading, spacing: 14) {

            sectionTitle("Card activity")

            if cardTransactions.isEmpty {

                VStack(spacing: 12) {

                    Image(systemName: "tray")
                        .font(.system(size: 28))
                        .foregroundStyle(AppColors.lavender)

                    Text("No transactions yet")
                        .font(.system(size: 14))
                        .foregroundStyle(
                            AppColors.primaryText.opacity(0.5)
                        )
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .modifier(CardManagementPanel())

            } else {

                VStack(spacing: 6) {

                    ForEach(cardTransactions) { transaction in

                        Button {

                            selectedTransaction = transaction

                        } label: {

                            TransactionRow(
                                transaction: transaction
                            )
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if transaction.id != cardTransactions.last?.id {
                            Divider()
                        }
                    }
                }
                .padding(16)
                .modifier(CardManagementPanel())
            }
        }
    }

    // MARK: - Section Title

    private func sectionTitle(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.system(size: 21, weight: .semibold))
            .foregroundStyle(AppColors.primaryText)
    }
}

// MARK: - Reusable Glass Panel

private struct CardManagementPanel: ViewModifier {

    func body(content: Content) -> some View {

        content
            .background {

                RoundedRectangle(cornerRadius: 22)
                    .fill(AppColors.surface.opacity(0.55))
            }
            .overlay {

                RoundedRectangle(cornerRadius: 22)
                    .strokeBorder(
                        Color.white.opacity(0.10),
                        lineWidth: 1
                    )
            }
    }
}

#Preview {

    CardsView(
        cards: .constant(BankCard.samples),
        transactions: BankTransaction.samples,
        onCardFreeze: { _ in }
    )
    .preferredColorScheme(.dark)
}
