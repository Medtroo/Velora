//
//  BalanceView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/13/26.
//

import SwiftUI

struct BalanceView: View {

    let balance: Decimal
    let monthlyGrowth: Double?

    @AppStorage("velora.balanceVisible")
    private var isBalanceVisible = true

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @ScaledMetric(relativeTo: .largeTitle)
    private var balanceFontSize: CGFloat = 42

    var body: some View {

        VStack(alignment: .leading, spacing: 14) {

            HStack {

                Text("TOTAL BALANCE")
                    .font(.system(size: 12, weight: .medium))
                    .tracking(2)
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.6)
                    )

                Spacer()

                Button {

                    withAnimation(
                        reduceMotion
                            ? nil
                            : .easeInOut(duration: 0.25)
                    ) {
                        isBalanceVisible.toggle()
                    }

                } label: {

                    Image(systemName: isBalanceVisible
                          ? "eye"
                          : "eye.slash")
                        .font(.system(size: 16))
                        .foregroundStyle(AppColors.lavender)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    isBalanceVisible
                        ? "Hide balance"
                        : "Show balance"
                )
            }

            Text(
                isBalanceVisible
                    ? balance.formatted(.currency(code: "USD"))
                    : "$••,•••.••"
            )
            .font(
                .system(
                    size: balanceFontSize,
                    weight: .semibold
                )
            )
            .tracking(-1.5)
            .foregroundStyle(AppColors.primaryText)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(.opacity)
            .accessibilityLabel(
                isBalanceVisible
                    ? balance.formatted(.currency(code: "USD"))
                    : "Balance hidden"
            )

            if isBalanceVisible {

                if let monthlyGrowth {

                    growthIndicator(monthlyGrowth)

                } else {

                    Text("Monthly change unavailable")
                        .font(.caption)
                        .foregroundStyle(
                            AppColors.primaryText.opacity(0.5)
                        )
                }

            } else {

                Text("Balance hidden")
                    .font(.caption)
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.5)
                    )
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {

            RoundedRectangle(cornerRadius: 24)
                .fill(AppColors.surface.opacity(0.55))
        }
        .overlay {

            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    Color.white.opacity(0.10),
                    lineWidth: 1
                )
        }
    }

    // MARK: - Growth Indicator

    private func growthIndicator(
        _ growth: Double
    ) -> some View {

        let color: Color

        if growth > 0 {

            color = AppColors.positive

        } else if growth < 0 {

            color = .red

        } else {

            color = AppColors.lavender
        }

        return HStack(spacing: 8) {

            HStack(spacing: 5) {

                Image(
                    systemName: growth > 0
                        ? "chart.line.uptrend.xyaxis"
                        : growth < 0
                            ? "chart.line.downtrend.xyaxis"
                            : "minus"
                )

                Text(
                    "\(growth > 0 ? "+" : "")\(growth, specifier: "%.1f")%"
                )
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background {

                Capsule()
                    .fill(color.opacity(0.12))
            }

            Text("Since start of month")
                .font(.caption)
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.5)
                )
        }
    }
}

#Preview {

    BalanceView(
        balance: 12480.50,
        monthlyGrowth: 8.4
    )
    .padding()
    .background(AppColors.background)
}
