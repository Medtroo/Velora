//
//  AuthField.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//

import SwiftUI

struct AuthField: View {

    let title: String
    let placeholder: String
    let icon: String

    @Binding var text: String

    var isSecure = false
    var keyboardType: UIKeyboardType = .default
    var contentType: UITextContentType? = nil

    @State private var isPasswordVisible = false

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.7)
                )

            HStack(spacing: 12) {

                Image(systemName: icon)
                    .font(.system(size: 17))
                    .foregroundStyle(AppColors.lavender)
                    .frame(width: 24)

                Group {

                    if isSecure && !isPasswordVisible {

                        SecureField(placeholder, text: $text)

                    } else {

                        TextField(placeholder, text: $text)
                    }
                }
                .font(.system(size: 15))
                .foregroundStyle(AppColors.primaryText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(keyboardType)
                .textContentType(contentType)

                if isSecure {

                    Button {

                        isPasswordVisible.toggle()

                    } label: {

                        Image(
                            systemName: isPasswordVisible
                                ? "eye.slash"
                                : "eye"
                        )
                        .foregroundStyle(
                            AppColors.primaryText.opacity(0.5)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(
                        isPasswordVisible
                            ? "Hide password"
                            : "Show password"
                    )
                }
            }
            .padding(18)
            .background {

                RoundedRectangle(cornerRadius: 16)
                    .fill(AppColors.surface.opacity(0.6))
            }
            .overlay {

                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        Color.white.opacity(0.10),
                        lineWidth: 1
                    )
            }
        }
    }
}

private struct AuthFieldPreview: View {

    @State private var email = ""
    @State private var password = ""

    var body: some View {

        VStack(spacing: 20) {

            AuthField(
                title: "Email address",
                placeholder: "name@example.com",
                icon: "envelope",
                text: $email
            )

            AuthField(
                title: "Password",
                placeholder: "Enter your password",
                icon: "lock",
                text: $password,
                isSecure: true
            )
        }
        .padding(24)
        .background(AppColors.background)
    }
}

#Preview {
    AuthFieldPreview()
        .preferredColorScheme(.dark)
}
