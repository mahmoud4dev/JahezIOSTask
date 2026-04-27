//
//  MovieCoordinator.swift
//  MovieListFeature
//
//  Created by Mahmoud Ragab on 25/04/2026.
//

import Foundation
import Combine
import CommonModule

public protocol MovieFlow {
    func openDetails(id: Int)
}
