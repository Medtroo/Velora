import SwiftUI

struct CardReflection: View {

    let style: CardStyle
    let dragOffset: CGSize
    let isDragging: Bool

    @State private var isAnimating = false

    var body: some View {
        GeometryReader { geometry in

            ZStack {

                // Automatic reflection
                reflectionBeam(in: geometry.size)
                    .rotationEffect(.degrees(28))
                    .position(
                        x: isAnimating
                            ? geometry.size.width * 1.8
                            : -geometry.size.width * 0.8,
                        y: geometry.size.height / 2
                    )
                    .animation(
                        .easeInOut(duration: 5)
                            .repeatForever(autoreverses: true),
                        value: isAnimating
                    )
                    .opacity(isDragging ? 0 : 1)

                // Interactive reflection
                reflectionBeam(in: geometry.size)
                    .rotationEffect(
                        .degrees(
                            28 + Double(dragOffset.width / 10)
                        )
                    )
                    .position(
                        x: geometry.size.width / 2
                            + dragOffset.width * 1.4,
                        y: geometry.size.height / 2
                            + dragOffset.height * 0.35
                    )
                    .opacity(isDragging ? 1 : 0)
            }
        }
        .clipped()
        .allowsHitTesting(false)
        .onAppear {
            isAnimating = true
        }
    }

    private func reflectionBeam(in size: CGSize) -> some View {

        LinearGradient(
            colors: style.reflectionColors,
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(
            width: size.width * 0.65,
            height: size.height * 2.5
        )
    }
}

#Preview {
    CardReflection(
        style: .signature,
        dragOffset: .zero,
        isDragging: false
    )
    .frame(height: 200)
    .background(AppColors.background)
}
