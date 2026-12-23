import SwiftUI

struct ContentView: View {

    @AppStorage("velora.hasCompletedOnboarding")
    private var hasCompletedOnboarding = false

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @StateObject private var auth = AuthViewModel()

    var body: some View {

        ZStack {

            AmbientBackground()

            // MARK: - Onboarding

            if !hasCompletedOnboarding {

                OnboardingView {

                    withAnimation(
                        reduceMotion
                            ? nil
                            : .easeInOut(duration: 0.4)
                    ) {
                        hasCompletedOnboarding = true
                    }
                }

            // MARK: - Checking Authentication Session

            } else if auth.isCheckingSession {

                ProgressView()
                    .tint(AppColors.lavender)

            // MARK: - Authenticated User

            } else if let userID = auth.userID,
                      !auth.isLoading {

                if auth.isEmailVerified {

                    // MARK: - Authenticated Wallet Session

                    WalletSessionView(
                        userID: userID,
                        displayName: auth.displayName,

                        onSignOut: auth.signOut,

                        onUpdateName: { name in

                            Task {

                                await auth.updateDisplayName(name)
                            }
                        }
                    )
                    .id(userID)

                } else {

                    // MARK: - Email Verification

                    EmailVerificationView(
                        email: auth.emailAddress,

                        isLoading: auth.isVerifyingEmail,

                        onSendEmail: {

                            Task {

                                await auth.sendVerificationEmail()
                            }
                        },

                        onCheckVerification: {

                            Task {

                                await auth.checkEmailVerification()
                            }
                        },

                        onSignOut: auth.signOut
                    )
                }

            } else {

                // MARK: - Authentication Flow

                AuthFlowView(

                    onSignIn: { email, password in

                        Task {

                            await auth.signIn(
                                email: email,
                                password: password
                            )
                        }
                    },

                    onRegister: { fullName, email, password in

                        Task {

                            await auth.register(
                                fullName: fullName,
                                email: email,
                                password: password
                            )
                        }
                    },

                    onResetPassword: { email in

                        Task {

                            await auth.resetPassword(
                                email: email
                            )
                        }
                    }
                )
                .disabled(auth.isLoading)
            }

            // MARK: - Loading Overlay

            if auth.isLoading {

                Color.black.opacity(0.45)
                    .ignoresSafeArea()

                ProgressView()
                    .tint(AppColors.lavender)
                    .padding(30)
                    .background {

                        RoundedRectangle(cornerRadius: 20)
                            .fill(AppColors.surface)
                    }
            }
        }
        .preferredColorScheme(.dark)

        // MARK: - Session Monitoring

        .task {

            await auth.monitorSession()
        }

        // MARK: - Authentication Alerts

        .alert(
            "Authentication",
            isPresented: Binding(

                get: {

                    auth.errorMessage != nil ||
                    auth.noticeMessage != nil
                },

                set: { newValue in

                    if !newValue {

                        auth.errorMessage = nil
                        auth.noticeMessage = nil
                    }
                }
            )
        ) {

            Button("OK", role: .cancel) {

                auth.errorMessage = nil
                auth.noticeMessage = nil
            }

        } message: {

            Text(
                auth.errorMessage ??
                auth.noticeMessage ??
                ""
            )
        }
    }
}
