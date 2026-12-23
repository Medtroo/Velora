//
//  WalletPersistenceTests.swift
//  Velora
//
//  Created by Nika Metreveli on 12/22/26.
//

import Foundation
import Testing

@testable import Velora

@MainActor
struct WalletPersistenceTests {

    @Test
    func walletSurvivesEncodingAndDecoding() throws {

        var originalWallet = WalletAccount.initial

        originalWallet.balanceInCents += 10_000

        originalWallet.cards[0].isFrozen = true

        originalWallet.notifications[0].isRead = true

        let encoded = try JSONEncoder().encode(
            originalWallet
        )

        let decoded = try JSONDecoder().decode(
            WalletAccount.self,
            from: encoded
        )

        #expect(decoded == originalWallet)
    }

    @Test
    func cardIdentifiersArePreserved() throws {

        let originalCard = BankCard.samples[0]

        let encoded = try JSONEncoder().encode(
            originalCard
        )

        let decoded = try JSONDecoder().decode(
            BankCard.self,
            from: encoded
        )

        #expect(decoded.id == originalCard.id)
    }

    @Test
    func transactionIdentifiersArePreserved() throws {

        let originalTransaction = BankTransaction.samples[0]

        let encoded = try JSONEncoder().encode(
            originalTransaction
        )

        let decoded = try JSONDecoder().decode(
            BankTransaction.self,
            from: encoded
        )

        #expect(decoded.id == originalTransaction.id)
    }
}
