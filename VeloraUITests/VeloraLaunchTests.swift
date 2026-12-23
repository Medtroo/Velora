//
//  VeloraLaunchTests.swift
//  Velora
//
//  Created by Nika Metreveli on 12/22/26.
//

import XCTest

final class VeloraLaunchTests: XCTestCase {

    @MainActor
    func testAppLaunchesWithoutCrashing() {

        let app = XCUIApplication()

        app.launch()

        XCTAssertEqual(
            app.state,
            .runningForeground
        )
    }
}
