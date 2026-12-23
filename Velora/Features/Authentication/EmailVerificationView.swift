//
//  EmailVerificationView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//

import Foundation
import SwiftUI

struct EmailVerificationView: View {

    let email: String
    let isLoading: Bool

    let onSendEmail: () -> Void
    let onCheckVerification: () -> Void
    let onSignOut: () -> Void

    var body: some View {

        ZStack {

            AmbientBackground()

            ScrollView(showsIndicators: false) {

                VStack(spacing: 24) {

                    // MARK: - Branding

                    Text("velora.")
                        .font(.system(size: 38, weight: .bold))
                        .tracking(-2)
                        .foregroundStyle(AppColors.primaryText)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )

                    // MARK: - Verification Icon

                    Image(systemName: "envelope.badge.shield.half.filled")
                        .font(.system(size: 38))
                        .foregroundStyle(AppColors.lavender)
                        .frame(width: 110, height: 110)
                        .background {

                            Circle()
                                .fill(AppColors.violet.opacity(0.2))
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
                        .padding(.top, 40)

                    // MARK: - Heading

                    Text("Verify your email")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(AppColors.primaryText)

                    Text(
                        "Confirm your email address to continue to your Velora account."
                    )
                    .font(.system(size: 15))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.6)
                    )
                    .multilineTextAlignment(.center)

                    // MARK: - Email Address

                    Text(email)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(AppColors.lavender)
                        .frame(maxWidth: .infinity)
                        .padding(18)
                        .background {

                            RoundedRectangle(cornerRadius: 16)
                                .fill(AppColors.surface)
                        }

                    // MARK: - Send Email

                    Button {
                        onSendEmail()
                    } label: {

                        Text("Send verification email")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(18)
                            .background {

                                RoundedRectangle(cornerRadius: 16)
                                    .fill(AppColors.violet)
                            }
                    }
                    .buttonStyle(.plain)

                    // MARK: - Check Verification

                    Button {
                        onCheckVerification()
                    } label: {

                        Text("I've verified my email")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(AppColors.lavender)
                            .frame(maxWidth: .infinity)
                            .padding(18)
                            .overlay {

                                RoundedRectangle(cornerRadius: 16)
                                    .strokeBorder(
                                        AppColors.lavender.opacity(0.3),
                                        lineWidth: 1
                                    )
                            }
                    }
                    .buttonStyle(.plain)

                    if isLoading {

                        ProgressView()
                            .tint(AppColors.lavender)
                    }

                    // MARK: - Sign Out

                    Button {
                        onSignOut()
                    } label: {

                        Text("Sign out")
                            .font(.system(size: 14))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.6)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(24)
                .disabled(isLoading)
            }
        }
    }
}

#Preview {

    EmailVerificationView(
        email: "nika@example.com",
        isLoading: false,
        onSendEmail: {},
        onCheckVerification: {},
        onSignOut: {}
    )
    .preferredColorScheme(.dark)
}
