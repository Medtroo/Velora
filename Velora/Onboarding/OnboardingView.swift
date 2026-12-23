//
//  OnboardingView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//

import SwiftUI

struct OnboardingView: View {

    let onFinish: () -> Void

    @State private var currentPage = 0

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private let pages = OnboardingPage.pages

    private var isLastPage: Bool {
        currentPage == pages.count - 1
    }

    var body: some View {

        ZStack {

            AmbientBackground()

            VStack(spacing: 24) {

                // Header

                HStack {

                    Text("velora.")
                        .font(.system(size: 30, weight: .bold))
                        .tracking(-1.5)
                        .foregroundStyle(AppColors.primaryText)

                    Spacer()

                    Button {
                        onFinish()
                    } label: {

                        Text("Skip")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.6)
                            )
                    }
                    .buttonStyle(.plain)
                }

                // Swipeable pages

                TabView(selection: $currentPage) {

                    ForEach(pages.indices, id: \.self) { index in

                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(
                    .page(indexDisplayMode: .never)
                )

                // Page indicators

                HStack(spacing: 7) {

                    ForEach(pages.indices, id: \.self) { index in

                        Capsule()
                            .fill(
                                currentPage == index
                                    ? AppColors.lavender
                                    : AppColors.primaryText.opacity(0.15)
                            )
                            .frame(
                                width: currentPage == index ? 24 : 7,
                                height: 7
                            )
                    }
                }
                .animation(
                    reduceMotion ? nil : .easeInOut(duration: 0.25),
                    value: currentPage
                )
                .accessibilityHidden(true)

                // Continue button

                Button {
                    nextPage()
                } label: {

                    HStack {

                        Spacer()

                        Text(
                            isLastPage
                                ? "Get started"
                                : "Continue"
                        )
                        .font(.system(size: 16, weight: .semibold))

                        Spacer()

                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundStyle(Color.white)
                    .padding(20)
                    .background {

                        RoundedRectangle(cornerRadius: 18)
                            .fill(AppColors.violet)
                    }
                    .shadow(
                        color: AppColors.violet.opacity(0.4),
                        radius: 16,
                        y: 6
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(24)
        }
    }

    private func nextPage() {

        if isLastPage {

            onFinish()

        } else {

            withAnimation(
                reduceMotion
                    ? nil
                    : .easeInOut(duration: 0.3)
            ) {
                currentPage += 1
            }
        }
    }
}
#Preview {

    OnboardingView(onFinish: {})

        .preferredColorScheme(.dark)
}
