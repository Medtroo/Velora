//
//  VeloraNotification.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//

import Foundation

enum NotificationKind: String, Codable {

    case payment
    case deposit
    case security
    case general
}

struct VeloraNotification: Identifiable, Codable, Equatable {

    var id = UUID()

    let title: String
    let message: String
    let date: Date
    let kind: NotificationKind

    var isRead: Bool = false
}

extension VeloraNotification {

    static let samples: [VeloraNotification] = [

        VeloraNotification(
            title: "Deposit received",
            message: "$250.00 has been added to your balance.",
            date: .now,
            kind: .deposit
        ),

        VeloraNotification(
            title: "Payment successful",
            message: "Your payment of $45.00 was completed.",
            date: .now.addingTimeInterval(-1440),
            kind: .payment
        ),

        VeloraNotification(
            title: "Welcome to Velora",
            message: "Your financial journey starts here.",
            date: .now.addingTimeInterval(-86400),
            kind: .general,
            isRead: true
        )
    ]
}
