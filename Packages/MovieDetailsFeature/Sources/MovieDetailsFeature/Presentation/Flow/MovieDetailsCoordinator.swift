//
//  MovieDetailsCoordinator.swift
//  MovieDetailsFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import SwiftUI
import CommonModule

public protocol MovieDetailsFlow {
    func back()
}

public class MovieDetailsCoordinator: MovieDetailsFlow {
    private var path: Binding<NavigationPath>?

    public init(path: Binding<NavigationPath>?) {
        self.path = path
    }

    public func back() {
        path?.wrappedValue.removeLast()
    }
}
