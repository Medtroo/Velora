//
//  CardBackView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct CardBackView: View {

    let card: BankCard

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: card.style.backColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            if card.style == .aurum || card.style == .argent {

                CardGrain()
                    .stroke(
                        card.style.textColor.opacity(0.10),
                        lineWidth: 0.35
                    )
                    .allowsHitTesting(false)
            }
            
            CardPattern(style: card.style)
                .stroke(
                    AppColors.champagne.opacity(0.15),
                    lineWidth: 0.7
                )
                .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 10) {

                HStack {
                    Text("velora.")
                        .font(.system(size: 22, weight: .bold))
                        .tracking(-1)

                    Spacer()

                    Text(card.cardName.uppercased())
                        .font(.system(size: 9, weight: .medium))
                        .tracking(2)
                        .foregroundStyle(AppColors.champagne)
                }

                // Magnetic stripe
                Rectangle()
                    .fill(Color.black.opacity(0.8))
                    .frame(height: 36)
                    .padding(.horizontal, -18)

                HStack(spacing: 10) {

                    // Signature panel
                    RoundedRectangle(cornerRadius: 5)
                        .fill(
                            LinearGradient(
                                colors: [
                                    AppColors.champagne,
                                    Color.white.opacity(0.9),
                                    AppColors.lavender
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 32)
                        .overlay(alignment: .leading) {
                            Text(card.cardholder)
                                .font(.system(size: 12))
                                .italic()
                                .foregroundStyle(Color.black.opacity(0.7))
                                .padding(.leading, 10)
                        }

                    // Masked security code
                    RoundedRectangle(cornerRadius: 5)
                        .fill(card.style.textColor.opacity(0.08))                        .frame(width: 65, height: 32)
                        .overlay {
                            Text("•••")
                                .tracking(3)
                        }
                }

                HStack {
                    Text("AUTHORIZED SIGNATURE")

                    Spacer()

                    Text("CVC")
                        .frame(width: 65)
                }
                .font(.system(size: 8))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.5)
                )

                Spacer(minLength: 0)

                Text("VELORA • DEMONSTRATION CARD")
                    .font(.system(size: 8, weight: .medium))
                    .tracking(1)
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.5)
                    )
            }
            .foregroundStyle(AppColors.primaryText)
            .padding(18)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    AppColors.champagne.opacity(0.4),
                    lineWidth: 1
                )
        }
        .overlay {
            if card.isFrozen {
                CardFrostOverlay()
                    .transition(.opacity)
            }
        }
    }
}

#Preview {
    CardBackView(
        card: BankCard(
            cardholder: "NIKA M.",
            lastFourDigits: "4821",
            expirationDate: "09/29",
            style: .signature
        )
    )
    .frame(width: 340, height: 214)
    .padding(24)
    .background(AppColors.background)
}
