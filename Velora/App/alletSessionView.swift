//
//  alletSessionView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//

import SwiftUI

struct WalletSessionView: View {

    let displayName: String
    let onSignOut: () -> Void
    let onUpdateName: (String) -> Void

    @StateObject private var store: WalletStore

    @State private var showDiscardConfirmation = false
    @State private var showSignOutWarning = false

    init(
        userID: String,
        displayName: String,
        onSignOut: @escaping () -> Void,
        onUpdateName: @escaping (String) -> Void
    ) {

        self.displayName = displayName
        self.onSignOut = onSignOut
        self.onUpdateName = onUpdateName

        _store = StateObject(
            wrappedValue: WalletStore(userID: userID)
        )
    }

    var body: some View {

        AppLockGate(onSignOut: requestSignOut) {

            ZStack {

                AmbientBackground()

                if store.isLoaded {

                    MainTabView(
                        onSignOut: requestSignOut,
                        displayName: displayName,
                        onUpdateName: onUpdateName,
                        wallet: $store.wallet
                    )
                    .disabled(
                        store.isSaving ||
                        store.hasUnsavedChanges
                    )
                    .safeAreaInset(edge: .top, spacing: 0) {

                        if store.hasUnsavedChanges ||
                            store.isSaving {

                            syncStatus
                        }
                    }

                } else {

                    VStack(spacing: 20) {

                        if store.isLoading {

                            ProgressView()
                                .tint(AppColors.lavender)

                            Text("Loading your wallet...")
                                .foregroundStyle(
                                    AppColors.primaryText
                                )

                        } else if let error = store.errorMessage {

                            Image(
                                systemName: "exclamationmark.icloud"
                            )
                            .font(.system(size: 40))
                            .foregroundStyle(AppColors.lavender)

                            Text("Unable to load wallet")
                                .font(.title2.bold())
                                .foregroundStyle(
                                    AppColors.primaryText
                                )

                            Text(error)
                                .font(.footnote)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(
                                    AppColors.primaryText.opacity(0.6)
                                )

                            Button("Try again") {

                                Task {
                                    await store.load()
                                }
                            }
                            .foregroundStyle(AppColors.lavender)
                        }

                        Button("Sign out") {
                            requestSignOut()
                        }
                        .foregroundStyle(AppColors.primaryText)
                    }
                    .padding(24)
                }
            }
        }

        // Load the account when the screen appears.

        .task {

            await store.load()
        }

        // Save whenever wallet information changes.

        .onChange(of: store.wallet) { _, _ in

            Task {

                await store.saveChanges()
            }
        }

        .confirmationDialog(
            "Discard unsaved changes?",
            isPresented: $showDiscardConfirmation,
            titleVisibility: .visible
        ) {

            Button("Reload cloud wallet", role: .destructive) {

                Task {

                    await store.load()
                }
            }

            Button("Cancel", role: .cancel) {}
        }

        .alert(
            "Wallet not saved",
            isPresented: $showSignOutWarning
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(
                "Wait for the wallet to finish saving, or resolve the synchronization error before signing out."
            )
        }
    }

    // MARK: - Sync Status

    private var syncStatus: some View {

        VStack(spacing: 10) {

            if store.isSaving {

                HStack(spacing: 8) {

                    ProgressView()
                        .tint(AppColors.lavender)

                    Text("Synchronizing wallet...")
                        .font(.system(size: 12))
                }

            } else if store.errorMessage != nil {

                Text("Wallet changes have not been saved.")
                    .font(.system(size: 13))

                HStack(spacing: 20) {

                    Button("Retry save") {

                        Task {

                            await store.saveChanges()
                        }
                    }

                    Button("Reload cloud wallet") {

                        showDiscardConfirmation = true
                    }
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AppColors.lavender)
            }
        }
        .foregroundStyle(AppColors.primaryText)
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(AppColors.surface)
    }

    // MARK: - Protected Sign Out

    private func requestSignOut() {

        guard !store.isSaving,
              !store.hasUnsavedChanges else {

            showSignOutWarning = true

            return
        }

        onSignOut()
    }
}
