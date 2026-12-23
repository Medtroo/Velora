//
//  TransactionDetailView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct TransactionDetailView: View {

    let transaction: BankTransaction

    @Environment(\.dismiss)
    private var dismiss

    var body: some View {

        ScrollView {

            VStack(spacing: 24) {

                HStack {

                    Text("Transaction details")
                        .font(.system(size: 20, weight: .semibold))

                    Spacer()

                    Button {
                        dismiss()
                    } label: {

                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(width: 40, height: 40)
                            .background(
                                Circle().fill(.ultraThinMaterial)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close transaction details")
                }

                Image(systemName: transaction.category.icon)
                    .font(.system(size: 30))
                    .foregroundStyle(AppColors.lavender)
                    .frame(width: 78, height: 78)
                    .background {

                        Circle()
                            .fill(AppColors.violet.opacity(0.15))
                    }

                VStack(spacing: 10) {

                    Text(transaction.merchant)
                        .font(.system(size: 18))

                    Text(transaction.formattedAmount)
                        .font(.system(size: 38, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(
                            transaction.direction == .incoming
                                ? AppColors.positive
                                : AppColors.primaryText
                        )

                    Label(
                        "Completed",
                        systemImage: "checkmark.circle.fill"
                    )
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AppColors.positive)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background {

                        Capsule()
                            .fill(AppColors.positive.opacity(0.1))
                    }
                }

                VStack(spacing: 18) {

                    LabeledContent(
                        "Category",
                        value: transaction.category.rawValue
                    )

                    Divider()

                    LabeledContent(
                        "Card",
                        value: transaction.cardStyle.rawValue
                    )

                    Divider()

                    LabeledContent("Date") {

                        Text(
                            transaction.date,
                            format: .dateTime
                                .month(.abbreviated)
                                .day()
                                .year()
                        )
                    }

                    Divider()

                    LabeledContent("Time") {

                        Text(
                            transaction.date,
                            format: .dateTime.hour().minute()
                        )
                    }

                    Divider()

                    LabeledContent(
                        "Type",
                        value: transaction.direction == .incoming
                            ? "Incoming"
                            : "Outgoing"
                    )
                }
                .font(.system(size: 14))
                .padding(20)
                .background {

                    RoundedRectangle(cornerRadius: 22)
                        .fill(AppColors.surface.opacity(0.7))
                }

                Text("VELORA • DEMO TRANSACTION")
                    .font(.system(size: 10))
                    .tracking(2)
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.4)
                    )
            }
            .padding(24)
        }
        .foregroundStyle(AppColors.primaryText)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}

#Preview {
    TransactionDetailView(
        transaction: BankTransaction.samples[0]
    )
}
