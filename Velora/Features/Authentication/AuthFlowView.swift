//
//  AuthFlowView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//

import Foundation
import SwiftUI

struct AuthFlowView: View {

    let onSignIn: (String, String) -> Void
    let onRegister: (String, String, String) -> Void
    let onResetPassword: (String) -> Void

    @State private var isRegistering = false

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    var body: some View {

        ZStack {

            if isRegistering {

                RegisterView(
                    onRegister: onRegister,
                    onBackToLogin: {
                        switchScreen()
                    }
                )
                .transition(.opacity)

            } else {

                LoginView(
                    onSignIn: onSignIn,
                    onCreateAccount: {
                        switchScreen()
                    },
                    onResetPassword: onResetPassword
                )
                .transition(.opacity)
            }
        }
    }

    private func switchScreen() {

        withAnimation(
            reduceMotion
                ? nil
                : .easeInOut(duration: 0.25)
        ) {
            isRegistering.toggle()
        }
    }
}

#Preview {
    AuthFlowView(
        onSignIn: { _, _ in },
        onRegister: { _, _, _ in },
        onResetPassword: { _ in }
    )
    .preferredColorScheme(.dark)
}
