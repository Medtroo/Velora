//
//  TransactionRow.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct TransactionRow: View {

    let transaction: BankTransaction

    private var categoryColor: Color {

        switch transaction.category {

        case .food:
            return .orange

        case .shopping:
            return .blue

        case .transport:
            return AppColors.lavender

        case .entertainment:
            return .pink

        case .income:
            return AppColors.positive

        case .transfer:
            return .cyan

        case .other:
            return .gray
        }
    }

    var body: some View {

        HStack(spacing: 14) {

            // Category icon
            Image(systemName: transaction.category.icon)
                .font(
                    .system(
                        size: 19,
                        weight: .medium
                    )
                )
                .foregroundStyle(categoryColor)
                .frame(width: 48, height: 48)
                .background {

                    RoundedRectangle(cornerRadius: 15)
                        .fill(categoryColor.opacity(0.12))
                }
                .overlay {

                    RoundedRectangle(cornerRadius: 15)
                        .strokeBorder(
                            categoryColor.opacity(0.15),
                            lineWidth: 1
                        )
                }

            // Transaction information
            VStack(alignment: .leading, spacing: 5) {

                Text(transaction.merchant)
                    .font(
                        .system(
                            size: 15,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(AppColors.primaryText)

                Text(transaction.category.rawValue)
                    .font(.system(size: 12))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.5)
                    )
            }

            Spacer(minLength: 8)

            // Amount and date
            VStack(alignment: .trailing, spacing: 5) {

                Text(transaction.formattedAmount)
                    .font(
                        .system(
                            size: 15,
                            weight: .semibold
                        )
                    )
                    .monospacedDigit()
                    .foregroundStyle(
                        transaction.direction == .incoming
                            ? AppColors.positive
                            : AppColors.primaryText
                    )

                Text(
                    transaction.date,
                    format: .dateTime.month(.abbreviated).day()
                )
                .font(.system(size: 11))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.45)
                )
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    TransactionRow(
        transaction: BankTransaction.samples[0]
    )
    .padding(24)
    .background(AppColors.background)
}
