import SwiftUI

struct MainTabView: View {

    let onSignOut: () -> Void
    let displayName: String
    let onUpdateName: (String) -> Void

    @Binding var wallet: WalletAccount

    @State private var selectedTab: AppTab = .home

    // MARK: - Main Body

    var body: some View {

        TabView(selection: $selectedTab) {

            ForEach(AppTab.allCases) { tab in

                screen(for: tab)
                    .tabItem {

                        Label(
                            tab.rawValue,
                            systemImage: tab.icon
                        )
                    }
                    .tag(tab)
                    .toolbar(.hidden, for: .tabBar)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {

            FloatingTabBar(
                selectedTab: $selectedTab
            )
        }
        .background(
            AppColors.background.ignoresSafeArea()
        )
        .preferredColorScheme(.dark)
    }

    // MARK: - Screen Selection

    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {

        switch tab {

        case .home:

            HomeView(
                transactions: wallet.transactions,
                balanceInCents: wallet.balanceInCents,
                onPayment: processPayment,
                cards: $wallet.cards,
                notifications: $wallet.notifications,
                onCardFreeze: toggleCardFreeze,
                displayName: displayName
            )

        case .cards:

            CardsView(
                cards: $wallet.cards,
                transactions: wallet.transactions,
                onCardFreeze: toggleCardFreeze
            )

        case .activity:

            ActivityView(
                transactions: wallet.transactions
            )

        case .analytics:

            AnalyticsView(
                transactions: wallet.transactions
            )

        case .profile:

            ProfileView(
                cardCount: wallet.cards.count,
                transactionCount: wallet.transactions.count,
                onSignOut: onSignOut,
                displayName: displayName,
                onUpdateName: onUpdateName
            )
        }
    }

    // MARK: - Payment Processing

    private func processPayment(
        action: PaymentAction,
        recipient: String,
        amountInCents: Int,
        card: BankCard
    ) -> String? {

        guard (1...1_000_000).contains(amountInCents) else {
            return "Invalid payment amount."
        }

        guard wallet.transactions.count
                < WalletAccount.maximumHistory else {
            return "Demo transaction history is full."
        }

        guard let currentCard = wallet.cards.first(
            where: { $0.id == card.id }
        ) else {
            return "Card not found."
        }

        var updatedWallet = wallet

        let direction: TransactionDirection
        let merchant: String

        switch action {

        case .send:

            guard !currentCard.isFrozen else {
                return "This card is frozen."
            }

            let cleanedRecipient = recipient.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            guard !cleanedRecipient.isEmpty,
                  cleanedRecipient.utf8.count <= 250 else {
                return "Please enter a valid recipient."
            }

            guard updatedWallet.balanceInCents >= amountInCents else {
                return "Insufficient funds."
            }

            updatedWallet.balanceInCents -= amountInCents

            direction = .outgoing
            merchant = cleanedRecipient

        case .topUp:

            let result = updatedWallet.balanceInCents
                .addingReportingOverflow(amountInCents)

            guard !result.overflow,
                  result.partialValue <=
                    WalletAccount.maximumBalanceInCents else {

                return "Balance limit exceeded."
            }

            updatedWallet.balanceInCents = result.partialValue

            direction = .incoming
            merchant = "Demo top-up"
        }

        // Create transaction.

        let transaction = BankTransaction(
            merchant: merchant,
            category: .transfer,
            amountInCents: amountInCents,
            direction: direction,
            date: .now,
            cardStyle: currentCard.style
        )

        updatedWallet.transactions.insert(
            transaction,
            at: 0
        )

        // Create notification.

        let formattedAmount = (Decimal(amountInCents) / 100)
            .formatted(.currency(code: "USD"))

        let isSending = action == .send

        let notification = VeloraNotification(

            title: isSending
                ? "Payment successful"
                : "Deposit received",

            message: isSending
                ? "Your payment of \(formattedAmount) to \(merchant) was completed."
                : "\(formattedAmount) has been added to your balance.",

            date: .now,

            kind: isSending ? .payment : .deposit
        )

        updatedWallet.notifications.insert(
            notification,
            at: 0
        )

        updatedWallet.notifications = Array(
            updatedWallet.notifications.prefix(
                WalletAccount.maximumHistory
            )
        )

        // Update the entire wallet together.

        wallet = updatedWallet

        return nil
    }

    // MARK: - Card Freezing

    private func toggleCardFreeze(_ cardID: UUID) {

        guard let index = wallet.cards.firstIndex(
            where: { $0.id == cardID }
        ) else {
            return
        }

        var updatedWallet = wallet

        updatedWallet.cards[index].isFrozen.toggle()

        let card = updatedWallet.cards[index]

        let notification = VeloraNotification(

            title: card.isFrozen
                ? "Card frozen"
                : "Card unfrozen",

            message: card.isFrozen
                ? "Your \(card.cardName) card has been frozen."
                : "Your \(card.cardName) card is active again.",

            date: .now,

            kind: .security
        )

        updatedWallet.notifications.insert(
            notification,
            at: 0
        )

        updatedWallet.notifications = Array(
            updatedWallet.notifications.prefix(
                WalletAccount.maximumHistory
            )
        )

        wallet = updatedWallet
    }
}

#Preview {

    @Previewable @State var wallet = WalletAccount.initial

    MainTabView(
        onSignOut: {},
        displayName: "Nika",
        onUpdateName: { _ in },
        wallet: $wallet
    )
}
