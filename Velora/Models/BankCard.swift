//
//  BankCard.swift
//  Velora
//
//  Created by Nika Metreveli on 12/13/26.
//

import Foundation

struct BankCard: Identifiable, Codable, Equatable {

    var id = UUID()

    let cardholder: String
    let lastFourDigits: String
    let expirationDate: String
    let style: CardStyle

    var isFrozen: Bool = false

    var cardName: String {
        style.rawValue
    }
}

extension BankCard {

    static let samples: [BankCard] = [

        BankCard(
            cardholder: "NIKA M.",
            lastFourDigits: "4821",
            expirationDate: "09/29",
            style: .signature
        ),

        BankCard(
            cardholder: "NIKA M.",
            lastFourDigits: "7936",
            expirationDate: "11/30",
            style: .obsidian
        ),

        BankCard(
            cardholder: "NIKA M.",
            lastFourDigits: "1058",
            expirationDate: "04/31",
            style: .aurum
        ),

        BankCard(
            cardholder: "NIKA M.",
            lastFourDigits: "6204",
            expirationDate: "08/30",
            style: .argent
        )
    ]
}
