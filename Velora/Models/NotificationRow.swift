//
//  NotificationRow.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//

import Foundation
import SwiftUI

struct NotificationRow: View {

    let notification: VeloraNotification

    private var iconName: String {

        switch notification.kind {
        case .payment:
            return "arrow.up.right"

        case .deposit:
            return "arrow.down.left"

        case .security:
            return "shield.checkered"

        case .general:
            return "bell"
        }
    }

    private var iconColor: Color {

        switch notification.kind {
        case .payment:
            return AppColors.lavender

        case .deposit:
            return Color.green

        case .security:
            return AppColors.champagne

        case .general:
            return AppColors.lavender
        }
    }

    var body: some View {

        HStack(spacing: 14) {

            Image(systemName: iconName)
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(iconColor)
                .frame(width: 48, height: 48)
                .background {

                    RoundedRectangle(cornerRadius: 14)
                        .fill(iconColor.opacity(0.12))
                }

            VStack(alignment: .leading, spacing: 6) {

                Text(notification.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)

                Text(notification.message)
                    .font(.system(size: 13))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.6)
                    )

                Text(
                    notification.date.formatted(
                        .relative(presentation: .named)
                    )
                )
                .font(.system(size: 11))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.4)
                )
            }

            Spacer(minLength: 8)

            if !notification.isRead {

                Circle()
                    .fill(AppColors.lavender)
                    .frame(width: 8, height: 8)
                    .shadow(
                        color: AppColors.violet,
                        radius: 5
                    )
            }
        }
        .padding(16)
        .background {

            RoundedRectangle(cornerRadius: 18)
                .fill(AppColors.surface.opacity(0.6))
        }
        .overlay {

            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(
                    Color.white.opacity(0.06),
                    lineWidth: 1
                )
        }
    }
}

#Preview {

    VStack(spacing: 12) {

        ForEach(VeloraNotification.samples) { notification in

            NotificationRow(notification: notification)
        }
    }
    .padding(20)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
