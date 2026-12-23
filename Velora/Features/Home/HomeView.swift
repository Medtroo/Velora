//
//  HomeView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/13/26.
//

import SwiftUI
import UIKit

struct HomeView: View {

    let transactions: [BankTransaction]

    let balanceInCents: Int

    let onPayment:
        (PaymentAction, String, Int, BankCard) -> String?

    @Binding var cards: [BankCard]

    @Binding var notifications: [VeloraNotification]
    let onCardFreeze: (UUID) -> Void
    let displayName: String
    
    @State private var selectedIndex = 0

    @State private var detailsCard: BankCard?

    @State private var paymentRequest: PaymentRequest?

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    
    @AppStorage("velora.homeHapticsEnabled")
    private var homeHapticsEnabled = true

    var body: some View {


        ZStack {

            AmbientBackground()

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    HomeHeader(
                        notifications: $notifications,
                        displayName: displayName
                    )
                    

                    // NEW: Dynamic balance
                    BalanceView(
                        balance: Decimal(balanceInCents) / 100,
                        monthlyGrowth: WalletMetrics(
                            balanceInCents: balanceInCents,
                            transactions: transactions
                        )
                        .monthlyGrowth()
                    )

                    CardWalletView(
                        cards: cards,
                        selectedIndex: $selectedIndex
                    )

                    if cards.indices.contains(selectedIndex) {

                        CardQuickActions(
                            isFrozen: cards[selectedIndex].isFrozen,

                            onSend: {
                                openPayment(.send)
                            },

                            onTopUp: {
                                openPayment(.topUp)
                            },

                            onFreeze: toggleFreeze,

                            onDetails: {
                                detailsCard = cards[selectedIndex]
                            }
                        )
                    }

                    RecentTransactionsView(
                        transactions: transactions
                    )
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .topLeading
                )
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }

        // Existing details sheet
        .sheet(item: $detailsCard) { card in

            CardDetailsView(card: card)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }

        // NEW: Payment sheet
        .sheet(item: $paymentRequest) { request in

            PaymentSheet(
                action: request.action,
                card: request.card,
                onSubmit: { recipient, cents in

                    let error = onPayment(
                        request.action,
                        recipient,
                        cents,
                        request.card
                    )

                    if error == nil && homeHapticsEnabled {
                        let generator =
                            UINotificationFeedbackGenerator()

                        generator.notificationOccurred(.success)
                        
                    }

                    return error
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Open Payment

    private func openPayment(_ action: PaymentAction) {

        guard cards.indices.contains(selectedIndex) else {
            return
        }

        paymentRequest = PaymentRequest(
            action: action,
            card: cards[selectedIndex]
        )
    }

    // MARK: - Freeze Card

    private func toggleFreeze() {

        guard cards.indices.contains(selectedIndex) else {
            return
        }

        if reduceMotion {

            onCardFreeze(cards[selectedIndex].id)
            
        } else {

            withAnimation(.easeInOut(duration: 0.35)) {

                onCardFreeze(cards[selectedIndex].id)
            }
        }

        if homeHapticsEnabled {

            let generator = UIImpactFeedbackGenerator(
                style: .medium
            )

            generator.impactOccurred()
        }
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
