//
//  BankTransactions.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import Foundation

enum TransactionCategory: String, CaseIterable, Codable {

    case food = "Food & Drink"
    case shopping = "Shopping"
    case transport = "Transport"
    case entertainment = "Entertainment"
    case income = "Income"
    case transfer = "Transfer"
    case other = "Other"

    var icon: String {

        switch self {

        case .food:
            return "cup.and.saucer.fill"

        case .shopping:
            return "bag.fill"

        case .transport:
            return "car.fill"

        case .entertainment:
            return "music.note"

        case .income:
            return "arrow.down.left"

        case .transfer:
            return "arrow.left.arrow.right"

        case .other:
            return "ellipsis"
        }
    }
}

enum TransactionDirection: String, Codable {

    case incoming
    case outgoing
}

struct BankTransaction: Identifiable, Codable, Equatable {

    var id = UUID()

    let merchant: String
    let category: TransactionCategory
    let amountInCents: Int
    let direction: TransactionDirection
    let date: Date
    let cardStyle: CardStyle

    var amount: Decimal {
        Decimal(amountInCents) / 100
    }

    var formattedAmount: String {

        let prefix = direction == .incoming ? "+" : "−"

        return prefix + amount.formatted(
            .currency(code: "USD")
        )
    }
}

extension BankTransaction {

    static let samples: [BankTransaction] = [

        BankTransaction(
            merchant: "Spotify",
            category: .entertainment,
            amountInCents: 1199,
            direction: .outgoing,
            date: .now,
            cardStyle: .signature
        ),

        BankTransaction(
            merchant: "Salary deposit",
            category: .income,
            amountInCents: 245000,
            direction: .incoming,
            date: .now.addingTimeInterval(-3600),
            cardStyle: .obsidian
        ),

        BankTransaction(
            merchant: "Starbucks",
            category: .food,
            amountInCents: 675,
            direction: .outgoing,
            date: .now.addingTimeInterval(-7200),
            cardStyle: .aurum
        ),

        BankTransaction(
            merchant: "Apple Store",
            category: .shopping,
            amountInCents: 14900,
            direction: .outgoing,
            date: .now.addingTimeInterval(-86400),
            cardStyle: .argent
        ),

        BankTransaction(
            merchant: "Uber",
            category: .transport,
            amountInCents: 2480,
            direction: .outgoing,
            date: .now.addingTimeInterval(-90000),
            cardStyle: .signature
        ),

        BankTransaction(
            merchant: "Amazon",
            category: .shopping,
            amountInCents: 8950,
            direction: .outgoing,
            date: .now.addingTimeInterval(-172800),
            cardStyle: .obsidian
        )
    ]
}
