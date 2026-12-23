//
//  WalletStore.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//

import SwiftUI
import Combine

@MainActor
final class WalletStore: ObservableObject {

    @Published var wallet = WalletAccount.initial

    @Published private(set) var isLoaded = false
    @Published private(set) var isLoading = false
    @Published private(set) var isSaving = false

    @Published private(set) var errorMessage: String?

    private let userID: String
    private let service = WalletService()

    private var revision = 0
    private var savedWallet: WalletAccount?

    init(userID: String) {

        self.userID = userID
    }

    var hasUnsavedChanges: Bool {

        guard let savedWallet else {
            return false
        }

        return wallet != savedWallet
    }

    // MARK: - Load Wallet

    func load() async {

        guard !isLoading, !isSaving else {
            return
        }

        isLoading = true
        isLoaded = false
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {

            let record = try await service.loadOrCreate(
                for: userID
            )

            wallet = record.wallet
            savedWallet = record.wallet
            revision = record.revision

            isLoaded = true

        } catch {

            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Save Changes

    func saveChanges() async {

        guard isLoaded,
              !isSaving,
              hasUnsavedChanges else {
            return
        }

        isSaving = true
        errorMessage = nil

        defer {
            isSaving = false
        }

        while hasUnsavedChanges {

            let snapshot = wallet
            let nextRevision = revision + 1

            do {

                try await service.save(
                    snapshot,
                    revision: nextRevision,
                    for: userID
                )

                savedWallet = snapshot
                revision = nextRevision

                print("Wallet saved successfully.")

            } catch {

                errorMessage = error.localizedDescription

                return
            }
        }
    }
}
