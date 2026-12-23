//
//  CardFlipEffect.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct CardFlipEffect: ViewModifier, Animatable {

    var angle: Double

    let card: BankCard

    var animatableData: Double {
        get {
            angle
        }
        set {
            angle = newValue
        }
    }

    func body(content: Content) -> some View {

        content
            .rotation3DEffect(
                .degrees(angle),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.5
            )
            .opacity(angle < 90 ? 1 : 0)
            .accessibilityHidden(angle >= 90)

            .overlay {
                CardBackView(card: card)
                    .rotation3DEffect(
                        .degrees(angle - 180),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: 0.5
                    )
                    .opacity(angle >= 90 ? 1 : 0)
                    .accessibilityHidden(angle < 90)
            }
    }
}
