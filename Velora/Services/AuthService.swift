//
//  AuthService.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//

import FirebaseAuth

@MainActor
struct AuthService {

    func signIn(
        email: String,
        password: String
    ) async throws -> User {

        let result = try await Auth.auth().signIn(
            withEmail: email,
            password: password
        )

        return result.user
    }

    func register(
        email: String,
        password: String
    ) async throws -> User {

        let result = try await Auth.auth().createUser(
            withEmail: email,
            password: password
        )

        return result.user
    }
    
    func sendPasswordReset(email: String) async throws {
        try await Auth.auth().sendPasswordReset(
            withEmail: email
        )
    }
    
    func sendVerificationEmail(for user: User) async throws {

        try await user.sendEmailVerification()
    }
    
    func checkEmailVerification(for user: User) async throws -> Bool {

        try await user.reload()

        if user.isEmailVerified {

            _ = try await user.getIDToken(
                forcingRefresh: true
            )
        }

        return user.isEmailVerified
    }

    func signOut() throws {

        try Auth.auth().signOut()
    }
}
