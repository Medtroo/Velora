//
//  WalletMetricsTests.swift
//  Velora
//
//  Created by Nika Metreveli on 12/22/26.
//

import Foundation
import Testing

@testable import Velora

@MainActor
struct WalletMetricsTests {

    // MARK: - Helpers

    private var calendar: Calendar {

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        return calendar
    }

    private func date(
        year: Int = 2026,
        month: Int,
        day: Int
    ) -> Date {

        calendar.date(
            from: DateComponents(
                year: year,
                month: month,
                day: day
            )
        )!
    }

    private func transaction(
        amount: Int,
        direction: TransactionDirection,
        date: Date
    ) -> BankTransaction {

        BankTransaction(
            merchant: "Test merchant",
            category: .transfer,
            amountInCents: amount,
            direction: direction,
            date: date,
            cardStyle: .signature
        )
    }

    // MARK: - Positive Growth

    @Test
    func positiveMonthlyGrowth() throws {

        let now = date(month: 12, day: 20)

        let metrics = WalletMetrics(
            balanceInCents: 120_000,

            transactions: [

                transaction(
                    amount: 20_000,
                    direction: .incoming,
                    date: date(month: 12, day: 10)
                )
            ]
        )

        let growth = try #require(
            metrics.monthlyGrowth(
                now: now,
                calendar: calendar
            )
        )

        #expect(abs(growth - 20) < 0.0001)
    }

    // MARK: - Negative Growth

    @Test
    func negativeMonthlyGrowth() throws {

        let metrics = WalletMetrics(
            balanceInCents: 90_000,

            transactions: [

                transaction(
                    amount: 10_000,
                    direction: .outgoing,
                    date: date(month: 12, day: 10)
                )
            ]
        )

        let growth = try #require(
            metrics.monthlyGrowth(
                now: date(month: 12, day: 20),
                calendar: calendar
            )
        )

        #expect(abs(growth - (-10)) < 0.0001)
    }

    // MARK: - Previous Month

    @Test
    func excludesPreviousMonthTransactions() throws {

        let metrics = WalletMetrics(
            balanceInCents: 100_000,

            transactions: [

                transaction(
                    amount: 25_000,
                    direction: .incoming,
                    date: date(month: 11, day: 25)
                )
            ]
        )

        let growth = try #require(
            metrics.monthlyGrowth(
                now: date(month: 12, day: 20),
                calendar: calendar
            )
        )

        #expect(growth == 0)
    }

    // MARK: - Zero Opening Balance

    @Test
    func handlesZeroOpeningBalance() {

        let metrics = WalletMetrics(
            balanceInCents: 50_000,

            transactions: [

                transaction(
                    amount: 50_000,
                    direction: .incoming,
                    date: date(month: 12, day: 10)
                )
            ]
        )

        let growth = metrics.monthlyGrowth(
            now: date(month: 12, day: 20),
            calendar: calendar
        )

        #expect(growth == nil)
    }
}
