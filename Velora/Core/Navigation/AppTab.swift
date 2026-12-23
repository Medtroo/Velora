//
//  AppTab.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import Foundation

enum AppTab: String, CaseIterable, Identifiable {

    case home = "Home"
    case cards = "Cards"
    case activity = "Activity"
    case analytics = "Analytics"
    case profile = "Profile"

    var id: String {
        rawValue
    }

    var icon: String {
        switch self {
        case .home:
            return "house.fill"
        case .cards:
            return "creditcard.fill"
        case .activity:
            return "arrow.left.arrow.right"
        case .analytics:
            return "chart.bar.xaxis"
        case .profile:
            return "person.crop.circle.fill"
        }
    }

    var subtitle: String {
        switch self {
        case .home:
            return "Your financial overview"
        case .cards:
            return "Manage your premium cards"
        case .activity:
            return "Your transactions and payments"
        case .analytics:
            return "Understand your spending"
        case .profile:
            return "Manage your account"
        }
    }
}
