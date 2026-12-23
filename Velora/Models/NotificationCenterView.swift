//
//  NotificationCenterView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//

import SwiftUI

struct NotificationCenterView: View {

    @Binding var notifications: [VeloraNotification]

    @Environment(\.dismiss)
    private var dismiss

    private var unreadCount: Int {

        notifications.filter {
            !$0.isRead
        }.count
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 24) {

            HStack {

                Text("Notifications")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)

                Spacer()

                Button {
                    dismiss()
                } label: {

                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppColors.primaryText)
                        .frame(width: 40, height: 40)
                        .background {

                            Circle()
                                .fill(AppColors.surface)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close notifications")
            }

            HStack {

                Text("\(unreadCount) unread")
                    .font(.system(size: 13))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.6)
                    )

                Spacer()

                Button {

                    withAnimation(.easeInOut(duration: 0.2)) {
                        markAllAsRead()
                    }

                } label: {

                    Text("Mark all as read")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AppColors.lavender)
                }
                .buttonStyle(.plain)
                .disabled(unreadCount == 0)
                .opacity(unreadCount == 0 ? 0.4 : 1)
            }

            ScrollView(showsIndicators: false) {

                LazyVStack(spacing: 12) {

                    if notifications.isEmpty {

                        Text("You're all caught up.")
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.6)
                            )
                            .padding(.top, 40)
                    }

                    ForEach(notifications) { notification in

                        Button {

                            withAnimation(.easeInOut(duration: 0.2)) {
                                markAsRead(notification)
                            }

                        } label: {

                            NotificationRow(
                                notification: notification
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(24)
        .background(
            AppColors.background.ignoresSafeArea()
        )
    }

    private func markAllAsRead() {

        for index in notifications.indices {
            notifications[index].isRead = true
        }
    }

    private func markAsRead(_ notification: VeloraNotification) {

        if let index = notifications.firstIndex(
            where: { $0.id == notification.id }
        ) {
            notifications[index].isRead = true
        }
    }
}

private struct NotificationCenterPreview: View {

    @State private var notifications =
        VeloraNotification.samples

    var body: some View {

        NotificationCenterView(
            notifications: $notifications
        )
    }
}

#Preview {
    NotificationCenterPreview()
        .preferredColorScheme(.dark)
}
