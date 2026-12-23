//
//  FloatingTabView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct FloatingTabBar: View {

    @Binding var selectedTab: AppTab

    @Namespace private var tabAnimation

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    var body: some View {

        HStack(spacing: 2) {

            ForEach(AppTab.allCases) { tab in

                tabButton(tab)
            }
        }
        .padding(6)
        .background {

            RoundedRectangle(cornerRadius: 28)
                .fill(.ultraThinMaterial)

            RoundedRectangle(cornerRadius: 28)
                .fill(AppColors.surface.opacity(0.55))
        }
        .overlay {

            RoundedRectangle(cornerRadius: 28)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.25),
                            AppColors.lavender.opacity(0.15),
                            Color.white.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(
            color: Color.black.opacity(0.35),
            radius: 20,
            x: 0,
            y: 8
        )
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .animation(
            reduceMotion
                ? nil
                : .spring(
                    response: 0.4,
                    dampingFraction: 0.78
                ),
            value: selectedTab
        )
        .sensoryFeedback(
            .selection,
            trigger: selectedTab
        )
    }

    // MARK: - Individual Tab Button

    private func tabButton(_ tab: AppTab) -> some View {

        let isSelected = selectedTab == tab

        return Button {

            selectedTab = tab

        } label: {

            VStack(spacing: 6) {

                Image(systemName: tab.icon)
                    .font(
                        .system(
                            size: 21,
                            weight: .medium
                        )
                    )
                    .scaleEffect(isSelected ? 1.08 : 1)

                Text(tab.rawValue)
                    .font(
                        .system(
                            size: 10,
                            weight: isSelected
                                ? .semibold
                                : .regular
                        )
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Capsule()
                    .fill(
                        isSelected
                            ? AppColors.lavender
                            : Color.clear
                    )
                    .frame(width: 14, height: 3)
            }
            .foregroundStyle(
                isSelected
                    ? AppColors.lavender
                    : AppColors.primaryText.opacity(0.45)
            )
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background {

                if isSelected {

                    RoundedRectangle(cornerRadius: 22)
                        .fill(
                            LinearGradient(
                                colors: [
                                    AppColors.violet.opacity(0.28),
                                    AppColors.lavender.opacity(0.08)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .matchedGeometryEffect(
                            id: "selectedTab",
                            in: tabAnimation
                        )
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.rawValue)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
    }
}

#Preview {
    FloatingTabBar(
        selectedTab: .constant(.home)
    )
    .padding(.vertical, 30)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
