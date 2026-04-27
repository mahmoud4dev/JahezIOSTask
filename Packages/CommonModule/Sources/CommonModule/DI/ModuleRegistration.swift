import Foundation

public protocol ModuleRegistration {
    func registerDependencies(container: DIContainer)
}
