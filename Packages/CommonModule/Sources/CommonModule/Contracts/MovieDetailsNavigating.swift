import Foundation

public protocol MovieDetailsNavigating: AnyObject {
    func navigateToMovieDetails(id: Int)
    func navigateBack()
}
