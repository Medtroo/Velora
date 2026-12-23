//
//  CardQuickActions.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct CardQuickActions: View {

    let isFrozen: Bool

    let onSend: () -> Void
    let onTopUp: () -> Void
    let onFreeze: () -> Void
    let onDetails: () -> Void

    var body: some View {

        HStack(spacing: 12) {

            actionButton(
                title: "Send",
                symbol: "arrow.up.right",
                action: onSend
            )

            actionButton(
                title: "Top Up",
                symbol: "plus",
                action: onTopUp
            )

            actionButton(
                title: isFrozen ? "Unfreeze" : "Freeze",
                symbol: isFrozen ? "sun.max" : "snowflake",
                isHighlighted: isFrozen,
                action: onFreeze
            )

            actionButton(
                title: "Details",
                symbol: "ellipsis",
                action: onDetails
            )
        }
    }
    
    private func actionButton(
        title: String,
        symbol: String,
        isHighlighted: Bool = false,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            VStack(spacing: 10) {

                Image(systemName: symbol)
                    .font(
                        .system(
                            size: 21,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        isHighlighted
                            ? Color.cyan
                            : AppColors.lavender
                    )
                    .frame(width: 58, height: 58)
                    .background {

                        Circle()
                            .fill(.ultraThinMaterial)

                        if isHighlighted {

                            Circle()
                                .fill(
                                    Color.cyan.opacity(0.12)
                                )
                        }
                    }
                    .overlay {

                        Circle()
                            .strokeBorder(
                                isHighlighted
                                    ? Color.cyan.opacity(0.5)
                                    : Color.white.opacity(0.15),
                                lineWidth: 1
                            )
                    }

                Text(title)
                    .font(
                        .system(
                            size: 11,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(AppColors.primaryText)
            }
            .frame(maxWidth: .infinity)
            .opacity(isEnabled ? 1 : 0.35)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

#Preview {
    CardQuickActions(
        isFrozen: false,
        onSend: {},
        onTopUp: {},
        onFreeze: {},
        onDetails: {}
    )
    .padding(24)
    .background(AppColors.background)
}
