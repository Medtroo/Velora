//
//  HomeHeader.swift
//  Velora
//
//  Created by Nika Metreveli on 12/13/26.
//

import SwiftUI

struct HomeHeader: View {

    @Binding var notifications: [VeloraNotification]
    let displayName: String

    @State private var showNotifications = false

    private var hasUnreadNotifications: Bool {

        notifications.contains {
            !$0.isRead
        }
    }

    var body: some View {

        HStack(spacing: 14) {

            // MARK: - Profile Avatar

            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            AppColors.violet.opacity(0.6),
                            AppColors.lavender.opacity(0.15)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 52, height: 52)
                .overlay {
                    Text(
                        String(displayName.prefix(1))
                            .uppercased()
                    )
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                }
                .overlay {
                    Circle()
                        .strokeBorder(
                            AppColors.lavender.opacity(0.4),
                            lineWidth: 1
                        )
                }

            // MARK: - Greeting

            VStack(alignment: .leading, spacing: 4) {

                Text("Good evening,")
                    .font(.system(size: 13))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.6)
                    )

                Text(displayName)
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
            }

            Spacer()

            // MARK: - Notification Button

            Button {
                showNotifications = true
            } label: {

                Image(systemName: "bell")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 48, height: 48)
                    .background {
                        Circle()
                            .fill(.ultraThinMaterial)
                    }
                    .overlay {
                        Circle()
                            .strokeBorder(
                                Color.white.opacity(0.18),
                                lineWidth: 1
                            )
                    }
                    .overlay(alignment: .topTrailing) {
                        if hasUnreadNotifications {

                            Circle()
                                .fill(AppColors.lavender)
                                .frame(width: 9, height: 9)
                                .shadow(
                                    color: AppColors.violet,
                                    radius: 6
                                )
                        }
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Notifications")
        }
        .frame(maxWidth: .infinity)
        .sheet(isPresented: $showNotifications) {

            NotificationCenterView(
                notifications: $notifications
            )
            .preferredColorScheme(.dark)
        }
    }
}

#Preview {

    HomeHeader(
        notifications: .constant(
            VeloraNotification.samples
        ),
        displayName: "Nika"
    )
    .padding()
    .background(AppColors.background)
}
