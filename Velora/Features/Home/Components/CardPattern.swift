//
//  CardPattern.swift
//  Velora
//
//  Created by Nika Metreveli on 12/13/26.
//

import SwiftUI

struct CardPattern: Shape {

    let style: CardStyle

    func path(in rect: CGRect) -> Path {

        var path = Path()

        let width = rect.width
        let height = rect.height

        switch style {

        // MARK: - Signature

        case .signature:

            for index in 0..<22 {

                let offset = CGFloat(index) * width * 0.035

                path.move(
                    to: CGPoint(
                        x: width * 0.35 + offset,
                        y: -15
                    )
                )

                path.addCurve(
                    to: CGPoint(
                        x: width * 0.45 + offset,
                        y: height + 15
                    ),
                    control1: CGPoint(
                        x: width * 0.1 + offset,
                        y: height * 0.35
                    ),
                    control2: CGPoint(
                        x: width * 0.95 + offset,
                        y: height * 0.6
                    )
                )
            }

        // MARK: - Obsidian

        case .obsidian:

            for index in -15..<25 {

                let offset = CGFloat(index) * width * 0.055

                path.move(
                    to: CGPoint(x: offset, y: 0)
                )

                path.addLine(
                    to: CGPoint(
                        x: offset + width * 0.7,
                        y: height
                    )
                )

                path.move(
                    to: CGPoint(
                        x: offset + width * 0.7,
                        y: 0
                    )
                )

                path.addLine(
                    to: CGPoint(x: offset, y: height)
                )
            }

        // MARK: - Aurum

        case .aurum:

            for index in 0..<22 {

                let offset = CGFloat(index) * width * 0.065

                path.addEllipse(
                    in: CGRect(
                        x: width * 0.65 - offset,
                        y: -height * 0.8 - offset,
                        width: width * 0.6 + offset * 2,
                        height: height * 1.4 + offset * 2
                    )
                )
            }

        // MARK: - Argent

        case .argent:

            for index in 0..<28 {

                let offset = CGFloat(index) * height * 0.055

                path.move(
                    to: CGPoint(
                        x: -10,
                        y: offset - height * 0.35
                    )
                )

                path.addCurve(
                    to: CGPoint(
                        x: width + 10,
                        y: offset + height * 0.2
                    ),
                    control1: CGPoint(
                        x: width * 0.35,
                        y: offset + height * 0.55
                    ),
                    control2: CGPoint(
                        x: width * 0.7,
                        y: offset - height * 0.5
                    )
                )
            }
        }

        return path
    }
}

struct CardGrain: Shape {

    func path(in rect: CGRect) -> Path {

        var path = Path()

        for index in 0..<75 {

            let y = CGFloat(index) * rect.height / 75

            path.move(
                to: CGPoint(x: 0, y: y)
            )

            path.addLine(
                to: CGPoint(x: rect.width, y: y)
            )
        }

        return path
    }
}
