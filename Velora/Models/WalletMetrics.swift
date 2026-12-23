//
//  WalletMetrics.swift
//  Velora
//
//  Created by Nika Metreveli on 12/22/26.
//

import Foundation

struct WalletMetrics {

    let balanceInCents: Int
    let transactions: [BankTransaction]

    func monthlyGrowth(
        now: Date = .now,
        calendar: Calendar = .current
    ) -> Double? {

        guard let month = calendar.dateInterval(
            of: .month,
            for: now
        ) else {
            return nil
        }

        let monthlyTransactions = transactions.filter {

            month.contains($0.date) &&
            $0.date <= now
        }

        let netChange = monthlyTransactions.reduce(
            Decimal.zero
        ) { total, transaction in

            let amount = Decimal(transaction.amountInCents)

            if transaction.direction == .incoming {

                return total + amount

            } else {

                return total - amount
            }
        }

        let openingBalance = Decimal(balanceInCents) - netChange

        guard openingBalance > 0 else {
            return nil
        }

        let growth = (netChange / openingBalance) * 100

        return NSDecimalNumber(decimal: growth).doubleValue
    }
}
