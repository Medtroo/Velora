//
//  AmbientBackground.swift
//  Velora
//
//  Created by Nika Metreveli on 12/13/26.
//

import SwiftUI

struct AmbientBackground: View {
    
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            AppColors.background

            RadialGradient(
                colors: [
                    AppColors.cobalt.opacity(isAnimating ? 0.95 : 0.70),
                    Color.clear
                ],
                center: .topTrailing,
                startRadius: 0,
                endRadius: 450
            )

            RadialGradient(
                colors: [
                    AppColors.violet.opacity(0.35),
                    Color.clear
                ],
                center: .leading,
                startRadius: 0,
                endRadius: 300
            )
        }
        .ignoresSafeArea()
    }
}

#Preview {
    AmbientBackground()
}
