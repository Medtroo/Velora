//
//  WalletService.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//

import Foundation
import FirebaseFirestore

@MainActor
struct WalletService {

    private let database = Firestore.firestore()

    private struct LegacyWallet: Decodable {

        let schemaVersion: Int
        let balanceInCents: Int
    }

    // MARK: - Load Wallet

    func loadOrCreate(
        for userID: String
    ) async throws -> WalletRecord {

        let reference = database
            .collection("users")
            .document(userID)

        let snapshot = try await reference.getDocument(
            source: .server
        )

        var wallet = WalletAccount.initial

        if snapshot.exists {

            if snapshot.get("schemaVersion") as? Int == 2 {

                return try snapshot.data(
                    as: WalletRecord.self
                )
            }

            // Migrate the previous wallet structure.

            let legacy = try snapshot.data(
                as: LegacyWallet.self
            )

            guard legacy.schemaVersion == 1 else {

                throw WalletServiceError.unsupportedSchema
            }

            wallet.balanceInCents = legacy.balanceInCents
        }

        let record = WalletRecord(
            schemaVersion: 2,
            revision: 0,
            wallet: wallet
        )

        do {

            let data = try Firestore.Encoder().encode(
                record
            )

            try await reference.setData(data)

            return record

        } catch {

            // Another session may have created the record.

            let latest = try await reference.getDocument(
                source: .server
            )

            if latest.exists,
               latest.get("schemaVersion") as? Int == 2 {

                return try latest.data(
                    as: WalletRecord.self
                )
            }

            throw error
        }
    }

    // MARK: - Save Wallet

    func save(
        _ wallet: WalletAccount,
        revision: Int,
        for userID: String
    ) async throws {

        let record = WalletRecord(
            schemaVersion: 2,
            revision: revision,
            wallet: wallet
        )

        let data = try Firestore.Encoder().encode(
            record
        )

        try await database
            .collection("users")
            .document(userID)
            .setData(data)
    }
}

enum WalletServiceError: Error {

    case unsupportedSchema
}
