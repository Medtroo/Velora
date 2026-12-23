//
//  OnboardingPage.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//

import Foundation

struct OnboardingPage: Identifiable {

    let id = UUID()
    let title: String
    let message: String
    let icon: String
}

extension OnboardingPage {

    static let pages: [OnboardingPage] = [

        OnboardingPage(
            title: "Banking, refined.",
            message: "Experience a new way to manage your premium card collection.",
            icon: "creditcard"
        ),

        OnboardingPage(
            title: "See the bigger picture.",
            message: "Understand your spending and explore your financial activity.",
            icon: "chart.bar.xaxis"
        ),

        OnboardingPage(
            title: "You're in control.",
            message: "Manage your demo cards and security preferences with confidence.",
            icon: "lock.shield"
        )
    ]
}
