//
//  MovieCoordinatorTests.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import XCTest
import SwiftUI
import MovieListFeature
import CommonModule

final class MovieCoordinatorTests: XCTestCase {
    func test_openDetails_appendsRouteToPath() {
        // GIVEN
        let sut = MovieCoordinator()

        // WHEN
        sut.openDetails(id: 123)

        // THEN
        XCTAssertEqual(sut.path.count, 1)
    }

    func test_back_removesLastRouteFromPath() {
        // GIVEN
        let sut = MovieCoordinator()
        sut.openDetails(id: 1)
        sut.openDetails(id: 2)

        // WHEN
        sut.back()

        // THEN
        XCTAssertEqual(sut.path.count, 1)
    }
}
