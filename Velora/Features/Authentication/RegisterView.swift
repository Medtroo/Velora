//
//  RegisterView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//

import SwiftUI

struct RegisterView: View {

    let onRegister: (String, String, String) -> Void
    let onBackToLogin: () -> Void

    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    @State private var errorMessage: String?

    var body: some View {

        ZStack {

            AmbientBackground()

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 24) {

                    // Header

                    HStack {

                        Button {
                            onBackToLogin()
                        } label: {

                            Image(systemName: "arrow.left")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(AppColors.primaryText)
                                .frame(width: 44, height: 44)
                                .background {

                                    Circle()
                                        .fill(AppColors.surface)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Back to sign in")

                        Spacer()

                        Text("velora.")
                            .font(.system(size: 28, weight: .bold))
                            .tracking(-1.5)
                            .foregroundStyle(AppColors.primaryText)
                    }

                    // Title

                    VStack(alignment: .leading, spacing: 10) {

                        Text("Create your account.")
                            .font(.system(size: 34, weight: .bold))
                            .tracking(-1.5)
                            .foregroundStyle(AppColors.primaryText)

                        Text("Start your journey with Velora.")
                            .font(.system(size: 15))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.5)
                            )
                    }
                    .padding(.vertical, 20)

                    // Registration fields

                    VStack(spacing: 18) {

                        AuthField(
                            title: "Full name",
                            placeholder: "Enter your name",
                            icon: "person",
                            text: $fullName,
                            contentType: .name
                        )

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
                            placeholder: "Create a password",
                            icon: "lock",
                            text: $password,
                            isSecure: true,
                            contentType: .newPassword
                        )

                        AuthField(
                            title: "Confirm password",
                            placeholder: "Repeat your password",
                            icon: "lock",
                            text: $confirmPassword,
                            isSecure: true,
                            contentType: .newPassword
                        )
                    }

                    // Validation error

                    if let errorMessage {

                        Label(
                            errorMessage,
                            systemImage: "exclamationmark.circle"
                        )
                        .font(.system(size: 13))
                        .foregroundStyle(Color.red.opacity(0.9))
                    }

                    // Registration button

                    Button {
                        register()
                    } label: {

                        Text("Create account")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(19)
                            .background {

                                RoundedRectangle(cornerRadius: 16)
                                    .fill(AppColors.violet)
                            }
                            .shadow(
                                color: AppColors.violet.opacity(0.4),
                                radius: 16,
                                y: 6
                            )
                    }
                    .buttonStyle(.plain)

                    // Return to login

                    HStack(spacing: 6) {

                        Text("Already have an account?")
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.6)
                            )

                        Button {
                            onBackToLogin()
                        } label: {

                            Text("Sign in")
                                .fontWeight(.semibold)
                                .foregroundStyle(AppColors.lavender)
                        }
                        .buttonStyle(.plain)
                    }
                    .font(.system(size: 13))
                    .frame(maxWidth: .infinity)
                }
                .padding(24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func register() {

        let cleanedName = fullName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let cleanedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanedName.isEmpty else {
            errorMessage = "Please enter your name."
            return
        }

        guard cleanedEmail.contains("@"),
              cleanedEmail.contains(".")
        else {
            errorMessage = "Please enter a valid email address."
            return
        }

        guard password.count >= 8 else {
            errorMessage = "Password must contain at least 8 characters."
            return
        }

        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }

        errorMessage = nil

        onRegister(cleanedName, cleanedEmail, password)
    }
}

#Preview {

    RegisterView(
        onRegister: { _, _, _ in
            print("Registration validation passed.")
        },
        onBackToLogin: {}
    )
    .preferredColorScheme(.dark)
}
