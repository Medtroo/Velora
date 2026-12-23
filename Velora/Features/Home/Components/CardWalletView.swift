//
//  CardWalletView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct CardWalletView: View {

    let cards: [BankCard]

    @Binding var selectedIndex: Int

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private var visibleDepth: Int {
        max(0, min(cards.count - 1, 3))
    }

    var body: some View {

        if cards.indices.contains(selectedIndex) {

            VStack(spacing: 12) {

                // MARK: - Wallet Header

                HStack {
                    Text("Your wallet")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(AppColors.primaryText)

                    Spacer()

                    Text("\(cards.count) CARDS")
                        .font(.system(size: 10, weight: .medium))
                        .tracking(2)
                        .foregroundStyle(AppColors.lavender)
                }

                // MARK: - Card Stack

                ZStack(alignment: .top) {

                    ForEach(
                        Array((1..<(visibleDepth + 1)).reversed()),
                        id: \.self
                    ) { depth in

                        let index = (selectedIndex + depth)
                            % cards.count

                        stackLayer(card: cards[index])
                            .padding(
                                .horizontal,
                                CGFloat(depth) * 12
                            )
                            .padding(
                                .top,
                                CGFloat(visibleDepth - depth) * 12
                            )
                    }

                    // Selected interactive card

                    BankCardView(
                        card: cards[selectedIndex]
                    )
                    .id(cards[selectedIndex].id)
                    .transition(.opacity)
                    .padding(
                        .top,
                        CGFloat(visibleDepth) * 12
                    )
                    .zIndex(1)
                }

                // MARK: - Navigation Controls

                HStack {

                    navigationButton(
                        symbol: "chevron.left",
                        label: "Previous card"
                    ) {
                        selectCard(at: selectedIndex - 1)
                    }

                    Spacer()

                    VStack(spacing: 4) {

                        Text(cards[selectedIndex].cardName)
                            .font(
                                .system(
                                    size: 16,
                                    weight: .semibold
                                )
                            )
                            .foregroundStyle(
                                AppColors.primaryText
                            )

                        Text(
                            "Card \(selectedIndex + 1) of \(cards.count)"
                        )
                        .font(.system(size: 11))
                        .foregroundStyle(
                            AppColors.primaryText.opacity(0.5)
                        )
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 20)
                            .onEnded { value in

                                let horizontal =
                                    value.translation.width

                                let vertical =
                                    value.translation.height

                                guard abs(horizontal) > 45,
                                      abs(horizontal) > abs(vertical)
                                else {
                                    return
                                }

                                if horizontal < 0 {
                                    selectCard(
                                        at: selectedIndex + 1
                                    )
                                } else {
                                    selectCard(
                                        at: selectedIndex - 1
                                    )
                                }
                            }
                    )

                    Spacer()

                    navigationButton(
                        symbol: "chevron.right",
                        label: "Next card"
                    ) {
                        selectCard(at: selectedIndex + 1)
                    }
                }

                // MARK: - Page Indicators

                HStack(spacing: 0) {

                    ForEach(cards.indices, id: \.self) { index in

                        Button {
                            selectCard(at: index)
                        } label: {

                            Capsule()
                                .fill(
                                    selectedIndex == index
                                    ? AppColors.lavender
                                    : Color.white.opacity(0.15)
                                )
                                .frame(
                                    width: selectedIndex == index
                                        ? 24 : 7,
                                    height: 7
                                )
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            "Select \(cards[index].cardName)"
                        )
                        .accessibilityAddTraits(
                            selectedIndex == index
                                ? .isSelected : []
                        )
                    }
                }
            }
        }
    }

    // MARK: - Background Card Layer

    private func stackLayer(card: BankCard) -> some View {

        RoundedRectangle(cornerRadius: 24)
            .fill(
                LinearGradient(
                    colors: card.style.backgroundColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .aspectRatio(1.586, contentMode: .fit)
            .overlay {

                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(
                        card.style.metalColor.opacity(0.45),
                        lineWidth: 1
                    )
            }
            .shadow(
                color: Color.black.opacity(0.2),
                radius: 8,
                x: 0,
                y: 4
            )
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // MARK: - Navigation Button

    private func navigationButton(
        symbol: String,
        label: String,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(.ultraThinMaterial)
                )
                .overlay {

                    Circle()
                        .strokeBorder(
                            Color.white.opacity(0.12),
                            lineWidth: 1
                        )
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: - Card Selection

    private func selectCard(at index: Int) {

        guard !cards.isEmpty else {
            return
        }

        let nextIndex =
            ((index % cards.count) + cards.count)
            % cards.count

        if reduceMotion {
            selectedIndex = nextIndex
        } else {

            withAnimation(
                .easeInOut(duration: 0.35)
            ) {
                selectedIndex = nextIndex
            }
        }
    }
}
