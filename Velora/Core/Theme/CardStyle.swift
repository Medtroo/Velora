//
//  CardStyle.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

enum CardStyle: String, CaseIterable, Codable {

    case signature = "Signature"
    case obsidian = "Obsidian"
    case aurum = "Aurum"
    case argent = "Argent"

    var backgroundColors: [Color] {
        switch self {

        case .signature:
            return [
                AppColors.surface,
                AppColors.violet.opacity(0.45),
                AppColors.background
            ]

        case .obsidian:
            return [
                Color(red: 0.06, green: 0.06, blue: 0.07),
                Color(red: 0.19, green: 0.20, blue: 0.23),
                Color.black
            ]

        case .aurum:
            return [
                Color(red: 0.68, green: 0.52, blue: 0.28),
                Color(red: 0.96, green: 0.88, blue: 0.66),
                Color(red: 0.76, green: 0.60, blue: 0.34)
            ]

        case .argent:
            return [
                Color(red: 0.55, green: 0.59, blue: 0.65),
                Color(red: 0.96, green: 0.97, blue: 0.99),
                Color(red: 0.65, green: 0.69, blue: 0.75)
            ]
        }
    }

    var textColor: Color {
        switch self {
        case .signature:
            return AppColors.primaryText

        case .obsidian:
            return Color.white

        case .aurum:
            return Color(red: 0.14, green: 0.10, blue: 0.05)

        case .argent:
            return Color(red: 0.07, green: 0.10, blue: 0.14)
        }
    }

    var accentColor: Color {
        switch self {
        case .signature:
            return AppColors.champagne

        case .obsidian:
            return Color(red: 0.75, green: 0.78, blue: 0.82)

        case .aurum:
            return Color(red: 0.35, green: 0.24, blue: 0.10)

        case .argent:
            return Color(red: 0.25, green: 0.30, blue: 0.38)
        }
    }

    var metalColor: Color {
        switch self {
        case .signature, .aurum:
            return AppColors.champagne

        case .obsidian, .argent:
            return Color(red: 0.80, green: 0.83, blue: 0.88)
        }
    }

    var chipColors: [Color] {
        [
            Color.white.opacity(0.9),
            metalColor,
            metalColor.opacity(0.5)
        ]
    }

    var patternColors: [Color] {
        [
            metalColor.opacity(0.05),
            metalColor.opacity(0.35),
            self == .signature
                ? AppColors.lavender.opacity(0.15)
                : metalColor.opacity(0.15)
        ]
    }

    var borderColors: [Color] {
        [
            metalColor.opacity(0.7),
            Color.white.opacity(0.05),
            self == .signature
                ? AppColors.lavender.opacity(0.4)
                : metalColor.opacity(0.6)
        ]
    }

    var backColors: [Color] {
        if self == .signature {
            return [
                AppColors.surface,
                AppColors.violet.opacity(0.25),
                AppColors.background
            ]
        }

        return Array(backgroundColors.reversed())
    }
}

extension CardStyle {

    var reflectionColors: [Color] {

        switch self {

        case .signature:
            return [
                Color.clear,
                AppColors.lavender.opacity(0.15),
                Color.cyan.opacity(0.35),
                Color.white.opacity(0.65),
                AppColors.champagne.opacity(0.5),
                Color.pink.opacity(0.3),
                AppColors.violet.opacity(0.15),
                Color.clear
            ]

        case .obsidian:
            return [
                Color.clear,
                Color.gray.opacity(0.05),
                Color.gray.opacity(0.15),
                Color.white.opacity(0.35),
                Color.white.opacity(0.12),
                Color.clear
            ]

        case .aurum:
            return [
                Color.clear,
                Color.orange.opacity(0.12),
                Color.yellow.opacity(0.25),
                Color.white.opacity(0.85),
                AppColors.champagne.opacity(0.65),
                Color.yellow.opacity(0.15),
                Color.clear
            ]

        case .argent:
            return [
                Color.clear,
                Color.blue.opacity(0.08),
                Color.cyan.opacity(0.20),
                Color.white.opacity(0.9),
                Color.white.opacity(0.45),
                Color.blue.opacity(0.10),
                Color.clear
            ]
        }
    }

    var reflectionOpacity: Double {

        switch self {
        case .signature:
            return 0.8

        case .obsidian:
            return 0.45

        case .aurum:
            return 0.75

        case .argent:
            return 0.85
        }
    }
}
