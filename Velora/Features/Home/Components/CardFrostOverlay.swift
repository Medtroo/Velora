//
//  CardFrostOverlay.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct CardFrostOverlay: View {

    private let iceColor = Color(
        red: 0.65,
        green: 0.87,
        blue: 1.0
    )

    var body: some View {

        ZStack {

            // Icy surface
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            iceColor.opacity(0.45),
                            iceColor.opacity(0.08),
                            iceColor.opacity(0.35)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Frost particles
            GeometryReader { geometry in

                ForEach(0..<18) { index in

                    Image(systemName: "snowflake")
                        .font(
                            .system(
                                size: CGFloat(8 + index % 4 * 4)
                            )
                        )
                        .foregroundStyle(
                            Color.white.opacity(0.18)
                        )
                        .position(
                            x: geometry.size.width
                                * CGFloat((index * 37) % 100)
                                / 100,
                            y: geometry.size.height
                                * CGFloat((index * 23) % 100)
                                / 100
                        )
                }
            }

            // Frozen status
            HStack(spacing: 10) {

                Image(systemName: "snowflake")
                    .font(.system(size: 22))

                Text("CARD FROZEN")
                    .font(
                        .system(
                            size: 12,
                            weight: .semibold
                        )
                    )
                    .tracking(2)
            }
            .foregroundStyle(iceColor)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.75))
            )
            .overlay {

                Capsule()
                    .strokeBorder(
                        iceColor.opacity(0.5),
                        lineWidth: 1
                    )
            }
            .shadow(
                color: iceColor.opacity(0.25),
                radius: 15
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay {

            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    iceColor.opacity(0.8),
                    lineWidth: 1.5
                )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    CardFrostOverlay()
        .frame(width: 340, height: 214)
        .background(AppColors.surface)
        .padding(24)
        .background(AppColors.background)
}
