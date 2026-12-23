//
//  RecentTransactionsView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct RecentTransactionsView: View {

    let transactions: [BankTransaction]

    private var recentTransactions: [BankTransaction] {

        Array(
            transactions
                .sorted { $0.date > $1.date }
                .prefix(4)
        )
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("Recent activity")
                .font(
                    .system(
                        size: 21,
                        weight: .semibold
                    )
                )
                .foregroundStyle(AppColors.primaryText)

            VStack(spacing: 6) {

                ForEach(recentTransactions) { transaction in

                    TransactionRow(
                        transaction: transaction
                    )

                    if transaction.id != recentTransactions.last?.id {

                        Divider()
                            .overlay(Color.white.opacity(0.04))
                    }
                }
            }
            .padding(16)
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
    }
}

#Preview {
    RecentTransactionsView(
        transactions: BankTransaction.samples
    )
    .padding(24)
    .background(AppColors.background)
}
