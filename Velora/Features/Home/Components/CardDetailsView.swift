//
//  CardDetailsView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct CardDetailsView: View {

    let card: BankCard

    @Environment(\.dismiss)
    private var dismiss

    var body: some View {

        VStack(alignment: .leading, spacing: 24) {

            HStack {

                Text("Card details")
                    .font(.title2.bold())

                Spacer()

                Button {
                    dismiss()
                } label: {

                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 40, height: 40)
                        .background(
                            Circle()
                                .fill(.ultraThinMaterial)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close card details")
            }

            Text(card.cardName)
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(AppColors.lavender)

            VStack(spacing: 18) {

                LabeledContent(
                    "Cardholder",
                    value: card.cardholder
                )

                Divider()

                LabeledContent(
                    "Card number",
                    value: "•••• \(card.lastFourDigits)"
                )

                Divider()

                LabeledContent(
                    "Expiration date",
                    value: card.expirationDate
                )

                Divider()

                LabeledContent("Status") {

                    Text(card.isFrozen ? "Frozen" : "Active")
                        .foregroundStyle(
                            card.isFrozen
                                ? Color.cyan
                                : AppColors.positive
                        )
                }
            }
            .font(.system(size: 14))

            Spacer(minLength: 0)
        }
        .padding(24)
        .foregroundStyle(AppColors.primaryText)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .background(AppColors.background.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}
