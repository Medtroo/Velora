//
//  WalletAccount.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//

import Foundation

struct WalletAccount: Codable, Equatable {

    var balanceInCents: Int
    var cards: [BankCard]
    var transactions: [BankTransaction]
    var notifications: [VeloraNotification]

    static let maximumHistory = 250
    static let maximumBalanceInCents = 1_000_000_000

    static let initial = WalletAccount(
        balanceInCents: 1_248_050,
        cards: BankCard.samples,
        transactions: BankTransaction.samples,
        notifications: VeloraNotification.samples
    )
}

struct WalletRecord: Codable {

    let schemaVersion: Int
    let revision: Int
    let wallet: WalletAccount
}
