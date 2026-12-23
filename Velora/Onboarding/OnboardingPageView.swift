//
//  OnboardingPageView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/17/26.
//

import Foundation
import SwiftUI

struct OnboardingPageView: View {

    let page: OnboardingPage

    var body: some View {

        VStack(spacing: 30) {

            ZStack {

                Circle()
                    .fill(

                        RadialGradient(
                            colors: [
                                AppColors.violet.opacity(0.4),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 120
                        )
                    )
                    .frame(width: 240, height: 240)

                Circle()
                    .strokeBorder(
                        AppColors.lavender.opacity(0.15),
                        lineWidth: 1
                    )
                    .frame(width: 190, height: 190)

                Circle()
                    .strokeBorder(
                        AppColors.lavender.opacity(0.3),
                        lineWidth: 1
                    )
                    .frame(width: 150, height: 150)

                Image(systemName: page.icon)
                    .font(.system(size: 60, weight: .light))
                    .foregroundStyle(AppColors.lavender)
                    .shadow(
                        color: AppColors.violet,
                        radius: 25
                    )
            }

            VStack(spacing: 16) {

                Text(page.title)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                    .tracking(-1.5)
                    .multilineTextAlignment(.center)

                Text(page.message)
                    .font(.system(size: 16))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.6)
                    )
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
            }
            .padding(.horizontal, 24)
        }
    }
}

#Preview {

    ZStack {

        AmbientBackground()

        OnboardingPageView(
            page: OnboardingPage.pages[0]
        )
    }
    .preferredColorScheme(.dark)
}
