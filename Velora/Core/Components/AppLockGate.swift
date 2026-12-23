//
//  AppLockGate.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//

import Foundation
import SwiftUI

struct AppLockGate<Content: View>: View {

    @AppStorage("velora.appLockEnabled")
    private var appLockEnabled = false

    @Environment(\.scenePhase)
    private var scenePhase

    @State private var isUnlocked = false
    @State private var isUnlocking = false
    @State private var lockGeneration = UUID()
    @State private var errorMessage: String?

    private let service = DeviceAuthService()

    let onSignOut: () -> Void

    @ViewBuilder let content: () -> Content

    private var isCovered: Bool {

        scenePhase != .active ||
        (appLockEnabled && !isUnlocked)
    }

    var body: some View {

        ZStack {

            // MARK: - Protected Content

            content()
                .opacity(isCovered ? 0 : 1)
                .allowsHitTesting(!isCovered)
                .accessibilityHidden(isCovered)

            // MARK: - Lock Screen

            if isCovered {

                AppColors.background
                    .ignoresSafeArea()

                if scenePhase == .active {

                    AmbientBackground()

                    VStack(spacing: 24) {

                        Text("velora.")
                            .font(.system(size: 38, weight: .bold))
                            .tracking(-2)
                            .foregroundStyle(AppColors.primaryText)

                        Image(systemName: "faceid")
                            .font(.system(size: 44))
                            .foregroundStyle(AppColors.lavender)
                            .frame(width: 110, height: 110)
                            .background {

                                Circle()
                                    .fill(
                                        AppColors.violet.opacity(0.2)
                                    )
                            }
                            .overlay {

                                Circle()
                                    .strokeBorder(
                                        AppColors.lavender.opacity(0.3),
                                        lineWidth: 1
                                    )
                            }
                            .shadow(
                                color: AppColors.violet.opacity(0.3),
                                radius: 30
                            )

                        Text("Velora is locked")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(AppColors.primaryText)

                        Text("Authenticate to access your wallet.")
                            .font(.system(size: 14))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.6)
                            )

                        Button {

                            Task {
                                await unlock()
                            }

                        } label: {

                            Label(
                                "Unlock Velora",
                                systemImage: "faceid"
                            )
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(18)
                            .background {

                                RoundedRectangle(cornerRadius: 16)
                                    .fill(AppColors.violet)
                            }
                        }
                        .buttonStyle(.plain)
                        .disabled(isUnlocking)

                        if isUnlocking {

                            ProgressView()
                                .tint(AppColors.lavender)
                        }

                        Button("Sign out") {
                            onSignOut()
                        }
                        .foregroundStyle(
                            AppColors.primaryText.opacity(0.6)
                        )
                        .disabled(isUnlocking)
                    }
                    .padding(32)
                }
            }
        }

        // MARK: - Application Lifecycle

        .onChange(of: scenePhase) { _, newPhase in

            if newPhase == .background {

                isUnlocked = false
                lockGeneration = UUID()
            }
        }

        .onChange(of: appLockEnabled) { _, _ in

            isUnlocked = false
            lockGeneration = UUID()
        }

        // MARK: - Authentication Error

        .alert(
            "App Lock",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { newValue in

                    if !newValue {
                        errorMessage = nil
                    }
                }
            )
        ) {

            Button("OK", role: .cancel) {
                errorMessage = nil
            }

        } message: {

            Text(errorMessage ?? "")
        }
    }

    // MARK: - Unlock Application

    private func unlock() async {

        guard !isUnlocking else { return }

        isUnlocking = true
        errorMessage = nil

        let generation = lockGeneration

        defer {
            isUnlocking = false
        }

        do {

            let success = try await service.authenticate()

            guard generation == lockGeneration else {
                return
            }

            if success {

                isUnlocked = true

            } else {

                errorMessage = "Authentication was unsuccessful."
            }

        } catch {

            guard generation == lockGeneration else {
                return
            }

            errorMessage = error.localizedDescription
        }
    }
}
