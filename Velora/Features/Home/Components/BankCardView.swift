//
//  BankCardView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/13/26.
//

import SwiftUI

struct BankCardView: View {

    let card: BankCard

    @State private var dragOffset: CGSize = .zero
    @State private var isDragging = false
    @State private var isFlipped = false

    // NEW: Motion manager
    @StateObject private var motion = CardMotionManager()

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @Environment(\.scenePhase)
    private var scenePhase

    // NEW: Computed properties
    private var effectiveOffset: CGSize {
        if isDragging {
            return dragOffset
        }

        return motion.isTilted ? motion.offset : .zero
    }

    private var isInteracting: Bool {
        isDragging || motion.isTilted
    }

    private var shouldTrackMotion: Bool {
        !reduceMotion && scenePhase == .active
    }

    var body: some View {
        ZStack {

            // Card background
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: card.style.backgroundColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Geometric pattern
            CardPattern(style: card.style)
                .stroke(
                    LinearGradient(
                        colors: card.style.patternColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.7
                )
                .allowsHitTesting(false)
            
            // NEW: Movement-responsive reflection
            CardReflection(
                style: card.style,
                dragOffset: effectiveOffset,
                isDragging: isInteracting
            )
            .blendMode(.screen)
            .opacity(
                card.isFrozen
                    ? 0.15
                    : card.style.reflectionOpacity
            )
            // Card content
            VStack(alignment: .leading, spacing: 16) {

                // Branding
                HStack {
                    Text("velora.")
                        .font(.system(size: 28, weight: .bold))
                        .tracking(-1.5)
                        .foregroundStyle(card.style.textColor)

                    Spacer()

                    Text(card.cardName.uppercased())
                        .font(.system(size: 10, weight: .medium))
                        .tracking(2)
                        .foregroundStyle(card.style.accentColor)
                }

                // Metallic chip and contactless symbol
                HStack {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(
                            LinearGradient(
                                colors: card.style.chipColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 32)
                        .overlay {
                            RoundedRectangle(cornerRadius: 7)
                                .strokeBorder(
                                    Color.white.opacity(0.3),
                                    lineWidth: 0.5
                                )
                        }

                    Spacer()

                    Image(systemName: "wave.3.right")
                        .font(.system(size: 24))
                        .foregroundStyle(card.style.accentColor)
                }

                Spacer(minLength: 0)

                // Masked card number
                Text("••••  \(card.lastFourDigits)")
                    .font(.system(size: 22, weight: .medium))
                    .tracking(4)
                    .monospacedDigit()
                    .foregroundStyle(card.style.textColor)
                // Cardholder and expiration date
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("CARDHOLDER")
                            .font(.system(size: 9))
                            .tracking(1.5)
                            .foregroundStyle(
                                card.style.textColor.opacity(0.85)
                            )

                        Text(card.cardholder)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(card.style.textColor)
                    }

                    Spacer()

                    VStack(alignment: .leading, spacing: 4) {
                        Text("EXPIRES")
                            .font(.system(size: 9))
                            .tracking(1.5)
                            .foregroundStyle(
                                card.style.textColor.opacity(0.85)
                            )

                        Text(card.expirationDate)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(card.style.textColor)
                    }

                    Spacer()

                    Text("Debit")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(card.style.accentColor)
                }
            }
            .padding(22)
        }

        // Card dimensions and clipping
        .aspectRatio(1.586, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 24))

        // Metallic border
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    LinearGradient(
                        colors: card.style.borderColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .overlay {
            if card.isFrozen {
                CardFrostOverlay()
                    .transition(.opacity)
            }
        }
        .modifier(
            CardFlipEffect(
                angle: isFlipped ? 180 : 0,
                card: card
            )
        )

        // Card shadow
        .shadow(
            color: Color.black.opacity(0.35),
            radius: 20,
            x: 0,
            y: 10
        )

        // NEW: Rotation uses effectiveOffset
        .rotation3DEffect(
            .degrees(Double(-effectiveOffset.height / 5)),
            axis: (x: 1, y: 0, z: 0)
        )
        .rotation3DEffect(
            .degrees(Double(effectiveOffset.width / 5)),
            axis: (x: 0, y: 1, z: 0)
        )

        // Existing drag gesture
        .gesture(
            DragGesture(coordinateSpace: .global)
                .onChanged { value in
                    isDragging = true

                    dragOffset = CGSize(
                        width: min(max(value.translation.width, -100), 100),
                        height: min(max(value.translation.height, -100), 100)
                    )
                }
                .onEnded { _ in
                    withAnimation(
                        .spring(
                            response: 0.45,
                            dampingFraction: 0.65
                        )
                    ) {
                        dragOffset = .zero
                        isDragging = false
                    }
                }
        )

        .simultaneousGesture(
            TapGesture()
                .onEnded {
                    if reduceMotion {
                        isFlipped.toggle()
                    } else {
                        withAnimation(.easeInOut(duration: 0.65)) {
                            isFlipped.toggle()
                        }
                    }
                }
        )
        // NEW: Start and manage motion tracking
        .task(id: shouldTrackMotion) {
            if shouldTrackMotion {
                await motion.trackMotion()
            }
        }
    }
}

#Preview {
    BankCardView(
        card: BankCard(
            cardholder: "NIKA M.",
            lastFourDigits: "4821",
            expirationDate: "09/29",
            style: .signature
        )
    )
    .padding(24)
    .background(AppColors.background)
}
