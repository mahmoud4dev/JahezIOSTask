//
//  MovieDetailsCoordinatorTests.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 27/04/2026.
//

import SwiftUI
import XCTest
import MovieDetailsFeature
import CommonModule

final class MovieDetailsCoordinatorTests: XCTestCase {
    func test_back_removesLastItemFromBoundPath() {
        // GIVEN
        var path = NavigationPath()
        path.append(1)
        path.append(2)
        let binding = Binding<NavigationPath>(
            get: { path },
            set: { path = $0 }
        )
        let sut = MovieDetailsCoordinator(path: binding)

        // WHEN
        sut.back()

        // THEN
        XCTAssertEqual(path.count, 1)
    }

    func test_back_whenPathIsNil_doesNotCrash() {
        // GIVEN
        let sut = MovieDetailsCoordinator(path: nil)

        // WHEN / THEN
        sut.back()
        XCTAssertTrue(true)
    }
}
