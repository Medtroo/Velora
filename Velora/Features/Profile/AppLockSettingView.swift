//
//  AppLockSettingView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//

import SwiftUI

struct AppLockSettingView: View {

    @AppStorage("velora.appLockEnabled")
    private var appLockEnabled = false

    private let service = DeviceAuthService()

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            Toggle(isOn: $appLockEnabled) {

                Label("App Lock", systemImage: "faceid")
                    .foregroundStyle(AppColors.primaryText)
            }
            .tint(AppColors.violet)
            .disabled(
                !appLockEnabled &&
                !service.canAuthenticate()
            )

            Text(
                "Protect your wallet using biometrics or your device passcode."
            )
            .font(.system(size: 12))
            .foregroundStyle(
                AppColors.primaryText.opacity(0.5)
            )
        }
        .padding(16)
        .background {

            RoundedRectangle(cornerRadius: 18)
                .fill(AppColors.surface)
        }
    }
}

#Preview {

    AppLockSettingView()
        .padding()
        .preferredColorScheme(.dark)
}
