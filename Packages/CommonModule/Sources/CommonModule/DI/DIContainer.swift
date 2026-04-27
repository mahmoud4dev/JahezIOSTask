import Foundation

public final class DIContainer {
    public static let shared = DIContainer()
    private init() {}

    private let lock = NSLock()
    private var factories: [String: (DIContainer) -> Any] = [:]
    private var singletons: [String: Any] = [:]
    private var pendingModules: [any ModuleRegistration] = []

    public func register<T>(
        _ type: T.Type,
        scope: ObjectScope = .transient,
        factory: @escaping (DIContainer) -> T
    ) {
        let key = String(describing: type)
        lock.lock(); defer { lock.unlock() }
        switch scope {
        case .transient:
            factories[key] = factory
        case .container:
            factories[key] = { [weak self] container in
                guard let self else { return factory(container) }
                self.lock.lock()
                if let cached = self.singletons[key] as? T {
                    self.lock.unlock()
                    return cached
                }
                self.lock.unlock()
                let instance = factory(container)
                self.lock.lock()
                self.singletons[key] = instance
                self.lock.unlock()
                return instance
            }
        }
    }

    public func resolve<T>(_ type: T.Type) -> T? {
        let key = String(describing: type)
        lock.lock()
        let factory = factories[key]
        lock.unlock()
        return factory?(self) as? T
    }

    public func addModule(_ module: any ModuleRegistration) {
        lock.lock(); defer { lock.unlock() }
        pendingModules.append(module)
    }

    public func registerModules() {
        pendingModules.forEach { $0.registerDependencies(container: self) }
    }
}
