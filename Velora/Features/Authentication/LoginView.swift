//
//  LoginView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//
import Foundation
import SwiftUI

struct LoginView: View {

    let onSignIn: (String, String) -> Void
    let onCreateAccount: () -> Void
    let onResetPassword: (String) -> Void

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?

    var body: some View {

        ZStack {

            AmbientBackground()

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 28) {

                    // MARK: - Branding

                    Text("velora.")
                        .font(.system(size: 42, weight: .bold))
                        .tracking(-2)
                        .foregroundStyle(AppColors.primaryText)
                        .padding(.top, 40)

                    // MARK: - Greeting

                    VStack(alignment: .leading, spacing: 10) {

                        Text("Welcome back.")
                            .font(
                                .system(
                                    size: 34,
                                    weight: .semibold
                                )
                            )
                            .foregroundStyle(AppColors.primaryText)

                        Text("Sign in to continue to your account.")
                            .font(.system(size: 15))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.6)
                            )
                    }

                    // MARK: - Authentication Fields

                    VStack(spacing: 20) {

                        AuthField(
                            title: "Email address",
                            placeholder: "name@example.com",
                            icon: "envelope",
                            text: $email,
                            keyboardType: .emailAddress,
                            contentType: .username
                        )

                        AuthField(
                            title: "Password",
                            placeholder: "Enter your password",
                            icon: "lock",
                            text: $password,
                            isSecure: true,
                            contentType: .password
                        )

                        // NEW: Password Recovery

                        Button {
                            resetPassword()
                        } label: {

                            Text("Forgot password?")
                                .font(
                                    .system(
                                        size: 13,
                                        weight: .medium
                                    )
                                )
                                .foregroundStyle(AppColors.lavender)
                                .frame(
                                    maxWidth: .infinity,
                                    alignment: .trailing
                                )
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: - Validation Error

                    if let errorMessage {

                        Label(
                            errorMessage,
                            systemImage: "exclamationmark.circle"
                        )
                        .font(.system(size: 13))
                        .foregroundStyle(
                            Color.red.opacity(0.9)
                        )
                    }

                    // MARK: - Sign In Button

                    Button {
                        signIn()
                    } label: {

                        HStack {

                            Spacer()

                            Text("Sign in")
                                .font(
                                    .system(
                                        size: 16,
                                        weight: .semibold
                                    )
                                )

                            Spacer()

                            Image(systemName: "arrow.right")
                                .font(.system(size: 16))
                        }
                        .foregroundStyle(.white)
                        .padding(18)
                        .background {

                            RoundedRectangle(cornerRadius: 18)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            AppColors.violet,
                                            AppColors.violet.opacity(0.6)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        .overlay {

                            RoundedRectangle(cornerRadius: 18)
                                .strokeBorder(
                                    AppColors.lavender.opacity(0.3),
                                    lineWidth: 1
                                )
                        }
                        .shadow(
                            color: AppColors.violet.opacity(0.25),
                            radius: 15,
                            y: 6
                        )
                    }
                    .buttonStyle(.plain)

                    // MARK: - Create Account

                    HStack(spacing: 6) {

                        Text("Don't have an account?")
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.6)
                            )

                        Button {
                            onCreateAccount()
                        } label: {

                            Text("Create account")
                                .fontWeight(.semibold)
                                .foregroundStyle(AppColors.champagne)
                        }
                        .buttonStyle(.plain)
                    }
                    .font(.system(size: 14))
                    .frame(maxWidth: .infinity)
                }
                .padding(24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    // MARK: - Password Recovery

    private func resetPassword() {

        let cleanedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard cleanedEmail.contains("@"),
              cleanedEmail.contains(".") else {

            errorMessage = "Please enter a valid email address."

            return
        }

        errorMessage = nil

        onResetPassword(cleanedEmail)
    }

    // MARK: - Sign In Validation

    private func signIn() {

        let cleanedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanedEmail.isEmpty else {

            errorMessage = "Please enter your email address."

            return
        }

        guard cleanedEmail.contains("@"),
              cleanedEmail.contains(".") else {

            errorMessage = "Please enter a valid email address."

            return
        }

        guard !password.isEmpty else {

            errorMessage = "Please enter your password."

            return
        }

        errorMessage = nil

        onSignIn(cleanedEmail, password)
    }
}

#Preview {

    LoginView(
        onSignIn: { _, _ in },
        onCreateAccount: {},
        onResetPassword: { _ in }
    )
    .preferredColorScheme(.dark)
}
