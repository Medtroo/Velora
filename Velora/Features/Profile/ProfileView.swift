//
//  ProfileView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct ProfileView: View {

    let cardCount: Int
    let transactionCount: Int
    
    @AppStorage("velora.homeHapticsEnabled")
    private var homeHapticsEnabled = true
    
    let onSignOut: () -> Void
    
    let displayName: String
    let onUpdateName: (String) -> Void

    @State private var isConfirmingSignOut = false

    @AppStorage("velora.balanceVisible")
    private var isBalanceVisible = true

    @State private var isEditingName = false
    @State private var draftName = ""

    // MARK: - Main Body

    var body: some View {

        ZStack {

            AmbientBackground()

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    header

                    profileCard

                    preferencesSection

                    securitySection
                    
                    signOutButton

                    footer
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .alert(
            "Edit profile",
            isPresented: $isEditingName
        ) {

            TextField("Display name", text: $draftName)

            Button("Cancel", role: .cancel) {}

            Button("Save") {
                saveName()
            }

        } message: {

            Text("Choose how your name appears in Velora.")
        }
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Profile")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(AppColors.primaryText)

            Text("Your account, your preferences.")
                .font(.system(size: 14))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.5)
                )
        }
    }

    // MARK: - Profile Card

    private var profileCard: some View {

        VStack(spacing: 18) {

            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            AppColors.violet,
                            AppColors.cobalt,
                            AppColors.surface
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 92, height: 92)
                .overlay {

                    Text(
                        String(displayName.prefix(1))
                            .uppercased()
                    )
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                }
                .overlay {

                    Circle()
                        .strokeBorder(
                            AppColors.lavender.opacity(0.5),
                            lineWidth: 1
                        )
                }
                .shadow(
                    color: AppColors.violet.opacity(0.35),
                    radius: 20
                )

            VStack(spacing: 6) {

                Text(displayName)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Text("Velora member")
                    .font(.system(size: 13))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.5)
                    )
            }

            Button {

                draftName = displayName
                isEditingName = true

            } label: {

                Label(
                    "Edit profile",
                    systemImage: "pencil"
                )
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AppColors.lavender)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background {

                    Capsule()
                        .fill(
                            AppColors.violet.opacity(0.15)
                        )
                }
                .overlay {

                    Capsule()
                        .strokeBorder(
                            AppColors.lavender.opacity(0.3),
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)

            Divider()

            HStack {

                statistic(
                    title: "Premium cards",
                    value: cardCount
                )

                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 1, height: 40)

                statistic(
                    title: "Transactions",
                    value: transactionCount
                )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .modifier(ProfilePanel())
    }

    // MARK: - Profile Statistics

    private func statistic(
        title: String,
        value: Int
    ) -> some View {

        VStack(spacing: 6) {

            Text(value.formatted(.number))
                .font(.system(size: 24, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AppColors.primaryText)

            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.5)
                )
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Preferences

    private var preferencesSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            sectionTitle("Privacy & preferences")

            VStack(spacing: 16) {

                HStack(spacing: 14) {

                    settingsIcon(
                        isBalanceVisible
                            ? "eye"
                            : "eye.slash"
                    )

                    VStack(alignment: .leading, spacing: 5) {

                        Text("Show balance")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(AppColors.primaryText)

                        Text("Display your account balance")
                            .font(.system(size: 11))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.5)
                            )
                    }

                    Spacer(minLength: 4)

                    Toggle("Show balance", isOn: $isBalanceVisible)
                        .labelsHidden()
                        .tint(AppColors.violet)
                }

                Divider()

                HStack(spacing: 14) {

                    settingsIcon("waveform")

                    VStack(alignment: .leading, spacing: 5) {

                        Text("Haptic feedback")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(AppColors.primaryText)

                        Text("Vibrations for Home actions")
                            .font(.system(size: 11))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.5)
                            )
                    }

                    Spacer(minLength: 4)

                    Toggle(
                        "Haptic feedback",
                        isOn: $homeHapticsEnabled
                    )
                    .labelsHidden()
                    .tint(AppColors.violet)
                }
            }
            .padding(16)
            .modifier(ProfilePanel())
        }
    }

    // MARK: - Security

    private var securitySection: some View {

        VStack(alignment: .leading, spacing: 14) {

            sectionTitle("Account & security")

            AppLockSettingView()

            VStack(spacing: 16) {

                settingsRow(
                    title: "Email verification",
                    subtitle: "Verified account",
                    icon: "envelope.badge.shield.half.filled"
                )

            }
            .padding(16)
            .modifier(ProfilePanel())
        }
    }

    // MARK: - Settings Row

    private func settingsRow(
        title: String,
        subtitle: String,
        icon: String
    ) -> some View {

        HStack(spacing: 14) {

            settingsIcon(icon)

            VStack(alignment: .leading, spacing: 5) {

                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(AppColors.primaryText)

                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.5)
                    )
            }

            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 16))
                .foregroundStyle(AppColors.positive)
        }
    }

    private func settingsIcon(
        _ symbol: String
    ) -> some View {

        Image(systemName: symbol)
            .font(.system(size: 20))
            .foregroundStyle(AppColors.lavender)
            .frame(width: 44, height: 44)
            .background {

                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        AppColors.violet.opacity(0.12)
                    )
            }
    }

    private func sectionTitle(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.system(size: 21, weight: .semibold))
            .foregroundStyle(AppColors.primaryText)
    }
    
    // MARK: - Sign Out

    private var signOutButton: some View {

        Button {

            isConfirmingSignOut = true

        } label: {

            Label(
                "Sign out",
                systemImage: "rectangle.portrait.and.arrow.right"
            )
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.red.opacity(0.9))
            .frame(maxWidth: .infinity)
            .padding(18)
            .modifier(ProfilePanel())
        }
        .buttonStyle(.plain)
        .confirmationDialog(
            "Sign out of Velora?",
            isPresented: $isConfirmingSignOut,
            titleVisibility: .visible
        ) {

            Button("Sign out", role: .destructive) {
                onSignOut()
            }

            Button("Cancel", role: .cancel) {}

        } message: {

            Text("Your synchronized wallet data will remain saved.")
        }
    }

    // MARK: - Footer

    private var footer: some View {

        VStack(spacing: 8) {

            Text("velora.")
                .font(.system(size: 27, weight: .bold))
                .tracking(-1.5)
                .foregroundStyle(AppColors.lavender)

            Text("Version 1.0")
                .font(.system(size: 12))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.4)
                )

            Text("Demonstration banking application")
                .font(.system(size: 10))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.3)
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }

    // MARK: - Save Profile

    private func saveName() {

        let cleanedName = draftName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanedName.isEmpty else {
            return
        }

        onUpdateName(String(cleanedName.prefix(24)))
    }
}

// MARK: - Reusable Profile Panel

private struct ProfilePanel: ViewModifier {

    func body(content: Content) -> some View {

        content
            .background {

                RoundedRectangle(cornerRadius: 24)
                    .fill(AppColors.surface.opacity(0.55))
            }
            .overlay {

                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(
                        Color.white.opacity(0.10),
                        lineWidth: 1
                    )
            }
    }
}

#Preview {

    ProfileView(
        cardCount: 4,
        transactionCount: 6,
        onSignOut: {},
        displayName: "Nika",
        onUpdateName: { _ in }
    )
    .preferredColorScheme(.dark)
}
