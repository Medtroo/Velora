//
//  AuthViewModel.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//


import SwiftUI
import Combine
import FirebaseAuth

@MainActor
final class AuthViewModel: ObservableObject {

    @Published private(set) var userID: String?
    
    @Published private(set) var displayName = "Velora member"

    @Published private(set) var isUpdatingProfile = false

    @Published private(set) var isCheckingSession = true

    @Published private(set) var isLoading = false

    @Published var errorMessage: String?
    
    @Published var noticeMessage: String?
    
    @Published private(set) var isEmailVerified = false

    @Published private(set) var emailAddress = ""

    @Published private(set) var isVerifyingEmail = false

    private let service = AuthService()

    // MARK: - Monitor Session

    func monitorSession() async {

        for await user in Auth.auth().authStateChanges {

            print(
                user == nil
                    ? "Firebase: Signed out"
                    : "Firebase: Signed in"
            )
            
            isEmailVerified = user?.isEmailVerified ?? false

            emailAddress = user?.email ?? ""

            userID = user?.uid

            displayName = user?.displayName ?? "Velora member"

            isCheckingSession = false
        }
    }

    // MARK: - Sign In

    func signIn(
        email: String,
        password: String
    ) async {

        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {

            _ = try await service.signIn(
                email: email,
                password: password
            )

        } catch {

            errorMessage = "Unable to sign in. Check your details and connection."
        }
    }

    // MARK: - Registration

    func register(
        fullName: String,
        email: String,
        password: String
    ) async {

        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {

            let user = try await service.register(
                email: email,
                password: password
            )

            let changeRequest = user.createProfileChangeRequest()

            changeRequest.displayName = fullName

            do {

                try await changeRequest.commitChanges()
                displayName = fullName

            } catch {

                errorMessage = "Account created, but your name could not be saved."
            }

        } catch {

            errorMessage = "Unable to create your account."
        }
    }
    
    // MARK: - Update Profile

    func updateDisplayName(_ name: String) async {

        guard !isUpdatingProfile,
              let user = Auth.auth().currentUser
        else {
            return
        }

        let cleanedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanedName.isEmpty else { return }

        let accountID = user.uid

        isUpdatingProfile = true

        defer {
            isUpdatingProfile = false
        }

        do {

            let changeRequest = user.createProfileChangeRequest()

            changeRequest.displayName = cleanedName

            try await changeRequest.commitChanges()

            guard Auth.auth().currentUser?.uid == accountID else {
                return
            }

            displayName = cleanedName

        } catch {

            errorMessage = "Unable to update your profile."
        }
    }
    
    func resetPassword(email: String) async {

        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil
        noticeMessage = nil

        defer {
            isLoading = false
        }

        do {
            try await service.sendPasswordReset(
                email: email
            )

            noticeMessage = """
            If an account exists for this email, \
            a password reset link will be sent.
            """

        } catch {
            errorMessage = "Unable to complete the request. Please try again later."
        }
    }
    
    // MARK: - Send Verification Email

    func sendVerificationEmail() async {

        guard !isVerifyingEmail,
              let user = Auth.auth().currentUser else {
            return
        }

        isVerifyingEmail = true
        errorMessage = nil
        noticeMessage = nil

        defer {
            isVerifyingEmail = false
        }

        do {

            try await service.sendVerificationEmail(
                for: user
            )

            noticeMessage = "Verification email sent. Check your inbox."

        } catch {

            errorMessage = "Unable to send verification email. Please try again later."
        }
    }
    
    // MARK: - Check Email Verification

    func checkEmailVerification() async {

        guard !isVerifyingEmail,
              let user = Auth.auth().currentUser else {
            return
        }

        isVerifyingEmail = true
        errorMessage = nil
        noticeMessage = nil

        defer {
            isVerifyingEmail = false
        }

        do {

            let verified = try await service.checkEmailVerification(
                for: user
            )

            guard Auth.auth().currentUser?.uid == user.uid else {
                return
            }

            isEmailVerified = verified

            if !verified {

                errorMessage = "Your email has not been verified yet."
            }

        } catch {

            errorMessage = "Unable to check verification status."
        }
    }

    // MARK: - Sign Out
    

    func signOut() {

        do {

            try service.signOut()

        } catch {

            errorMessage = "Unable to sign out."
        }
    }
}
