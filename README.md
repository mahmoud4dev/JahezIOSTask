# JahezTask — iOS Movie Browser

A modular iOS application built with SwiftUI that allows users to browse movies, filter by genre, and view detailed movie information. The app is architected using Swift Package Manager (SPM) with feature-based modularization, clean architecture, and a custom dependency injection container.

---

## Features

- **Movie List** — Browse a paginated list of popular movies with infinite scroll
- **Genre Filter** — Filter movies by genre using a horizontal genre chip selector
- **Search** — Search movies by title in real-time
- **Movie Details** — View full movie details including overview, rating, release date, runtime, genres, and production companies
- **Offline Support** — Core Data caching for movies, genres, and movie details
- **Image Loading** — Async image loading with Kingfisher

---

## Architecture

The app follows **Clean Architecture** within each feature module, organized into three layers:

```
Presentation  →  Domain  →  Data
(ViewModel)      (UseCase)   (Repository → Remote + Local)
```

Each layer only depends inward — the Domain layer has no knowledge of networking or databases, and the Presentation layer only communicates through Use Cases.

---

## Modular Structure

The project is split into **5 independent Swift Packages** plus the App target:

```
 PROJECT ROOT
 ├── JahezTask.xcodeproj
 ├── JahezTask/          (App Target — 3 files only)
 │   ├── JahezTaskApp.swift
 │   ├── AppCoordinator.swift
 │   └── AppRoute.swift
 ├── JahezTaskTests/
 └── Packages/
     ├── CommonModule/        ← independent package (no dependencies)
     ├── NetworkingKit/       ← independent package (no dependencies)
     ├── PersistenceKit/      ← independent package (no dependencies)
     ├── MovieDetailsFeature/ ← depends on Common + Networking + Persistence
     └── MovieListFeature/    ← depends on Common + Networking + Persistence
```

---

## Dependency Graph

```
 DEPENDENCY GRAPH (arrows = "imports / depends on")
 ════════════════════════════════════════════════════════════════

                    ┌─────────────────────────────────────┐
                    │             App Target               │
                    │                                      │
                    │  init() {                            │
                    │    DIContainer.addModule(            │
                    │      MovieListModuleDIContainer())   │
                    │    DIContainer.addModule(            │
                    │      MovieDetailsModuleDIContainer())│
                    │    DIContainer.registerModules()     │
                    │  }                                   │
                    │  AppCoordinator: MovieDetailsNav.    │
                    └──────┬──────────────┬───────────────┘
                           │              │
                    import │              │ import
                           ▼              ▼
          ┌────────────────────┐  ┌──────────────────────┐
          │  MovieListFeature  │  │ MovieDetailsFeature   │
          │  Package.swift     │  │ Package.swift         │
          │                    │  │                       │
          │  ┌─ DI ──────────┐ │  │ ┌─ DI ─────────────┐ │
          │  │MovieListModule│ │  │ │MovieDetailsModule  │ │
          │  │DIContainer    │ │  │ │DIContainer        │ │
          │  │(entry point)  │ │  │ │(entry point)      │ │
          │  └───────────────┘ │  │ │MovieDetailsViewModel│
          │  ┌─ Data ────────┐ │  │ │Factory            │ │
          │  │ MoviesService │ │  │ └───────────────────┘ │
          │  │ MoviesLocal   │ │  │ ┌─ Data ───────────┐  │
          │  │ Service       │ │  │ │MovieDetailsService│  │
          │  │ MovieRepo     │ │  │ │MovieDetailsLocal  │  │
          │  └───────────────┘ │  │ │Service            │  │
          │  ┌─ Domain ──────┐ │  │ │MovieDetailsRepo   │  │
          │  │ MovieListModel│ │  │ └───────────────────┘  │
          │  │ GenresModel   │ │  │ ┌─ Domain ──────────┐  │
          │  │ MovieUseCase  │ │  │ │MovieDetailsModel   │  │
          │  └───────────────┘ │  │ │MovieDetailsUseCase │  │
          │  ┌─ Presentation ┐ │  │ └───────────────────┘  │
          │  │ MovieView     │ │  │ ┌─ Presentation ────┐  │
          │  │ MovieViewModel│ │  │ │MovieDetailsView    │  │
          │  │ MovieCoord.   │ │  │ │MovieDetailsViewModel  │
          │  └───────────────┘ │  │ └───────────────────┘  │
          └─────────┬──────────┘  └──────────┬─────────────┘
                    │                         │
          import    │    (path: "../")        │  import
                    └────────────┬────────────┘
                                 │
                    ┌────────────▼────────────┐
                    │      CommonModule        │
                    │      Package.swift       │
                    │                          │
                    │  • DIContainer           │
                    │    (Registry Pattern)    │
                    │  • ModuleRegistration    │
                    │    protocol              │
                    │  • ObjectScope enum      │
                    │  • MovieDetailsNavigating│
                    │    protocol (contract)   │
                    └────────────┬─────────────┘
                                 │ (no deps on other packages)
                    ┌────────────┴────────────┐
                    │                         │
        ┌───────────▼──────────┐  ┌───────────▼──────────┐
        │    NetworkingKit     │  │    PersistenceKit     │
        │    Package.swift     │  │    Package.swift      │
        │                      │  │                       │
        │  • NetworkManager    │  │ • CoreDataManager     │
        │  • NetworkSendable   │  │   (Bundle.module)     │
        │    Protocol          │  │ • LocalDbManager      │
        │  • BaseEndpoint      │  │   protocol            │
        │  • NetworkError      │  │ • JahezTask           │
        │  • HTTPMethod        │  │   .xcdatamodeld       │
        │  • CodableExt        │  │   (resource)          │
        │  (no pkg deps)       │  │   (no pkg deps)       │
        └──────────────────────┘  └───────────────────────┘
```

---

## Cross-Feature Communication

Features never import each other. Navigation is handled through protocols defined in CommonModule and implemented by the App target:

```
 HOW MODULES COMMUNICATE (no feature imports another feature)
 ════════════════════════════════════════════════════════════════

  User taps movie in MovieView
          │
          ▼
  MovieViewModel.movieFlow?.openDetails(id: 5)
          │  calls protocol from MovieListFeature
          ▼
  movieDetailsNavigator?.navigateToMovieDetails(id: 5)
  [MovieDetailsNavigating — defined in CommonModule]
          │
          ▼
  AppCoordinator.navigateToMovieDetails(id: 5)
  [App target — implements the protocol, knows BOTH features]
          │
          ├── resolves MovieDetailsViewModelFactory from DIContainer
          ├── calls factory.makeViewModel(movieId: 5)
          └── pushes MovieDetailsView onto NavigationStack
```

---

## Packages

### CommonModule
Shared infrastructure with zero external dependencies.

| File | Responsibility |
|---|---|
| `DIContainer` | Thread-safe registry-pattern DI container with transient and singleton scopes |
| `ModuleRegistration` | Protocol each feature module implements to register its dependencies |
| `ObjectScope` | Enum defining `.transient` (new instance) and `.container` (singleton) lifetimes |
| `MovieDetailsNavigating` | Navigation contract allowing MovieListFeature to trigger MovieDetailsFeature without importing it |

### NetworkingKit
Generic HTTP networking layer with no business logic.

| File | Responsibility |
|---|---|
| `NetworkManager` | Executes URLSession requests, logs, and parses responses |
| `BaseEndpoint` | Protocol for defining API endpoints (path, method, parameters) |
| `NetworkError` | Typed network errors (badURL, noData, decodingError, serverError) |
| `HTTPMethod` | Enum for GET, POST, PUT, DELETE |
| `APISetting` | Base URL and API key configuration |

### PersistenceKit
Core Data stack packaged as a standalone module.

| File | Responsibility |
|---|---|
| `CoreDataManager` | Shared persistent container using `Bundle.module` for SPM resource loading |
| `LocalDbManagerProtocol` | Protocol abstracting Core Data operations for testability |
| `JahezTask.xcdatamodeld` | Core Data model with `MovieLocal`, `GenresLocal`, `MovieDetailsLocal` entities |

### MovieListFeature
Self-contained feature module for browsing movies and genres.

```
MovieListFeature/
├── DI/
│   └── MovieListModuleDIContainer    ← Registers all feature dependencies
├── Data/
│   ├── DataMapping/MovieDTO          ← API response model
│   ├── Remote/MoviesService          ← API calls (genres list, movies list)
│   ├── Local/MoviesLocalService      ← Core Data read/write
│   └── Repository/MovieRepository    ← Combines remote + local with cache logic
├── Domain/
│   ├── Entity/MovieModel             ← GenresModel, MovieListModel
│   ├── Interface/MovieRepositoryProtocol
│   └── UseCase/MovieUseCase          ← getGenresList(), getMoviesList(page:)
└── Presentation/
    ├── View/MovieView                ← SwiftUI grid with genre chips and search
    ├── ViewModel/MovieViewModel      ← @MainActor ObservableObject, pagination state
    ├── ViewModel/MovieData           ← Presentation models (MovieListData, GenresData)
    └── Flow/MovieCoordinator         ← MovieFlow protocol for navigation
```

### MovieDetailsFeature
Self-contained feature module for displaying movie details.

```
MovieDetailsFeature/
├── DI/
│   ├── MovieDetailsModuleDIContainer ← Registers all feature dependencies
│   └── MovieDetailsViewModelFactory  ← Creates ViewModel with movieId at runtime
├── Data/
│   ├── DataMapping/MovieDetailsDTO   ← API response model
│   ├── Remote/MovieDetailsService    ← API call for movie details
│   ├── Local/MovieDetailsLocalService← Core Data read/write
│   └── Repository/MovieDetailsRepository
├── Domain/
│   ├── Entity/MovieDetailsModel      ← Full movie details model
│   ├── Interface/MovieDetailsRepositoryProtocol
│   └── UseCase/MovieDetailsUseCase   ← getMovieDetails(id:)
└── Presentation/
    ├── View/MovieDetailsView         ← SwiftUI details screen
    ├── ViewModel/MovieDetailsViewModel← @MainActor ObservableObject
    ├── ViewModel/MovieDetailsData    ← Presentation model
    └── Flow/MovieDetailsCoordinator  ← Back navigation
```

---

## Dependency Injection

The app uses a custom `DIContainer` (no third-party DI libraries) based on the registry pattern:

```swift
// App startup
DIContainer.shared.addModule(MovieListModuleDIContainer())
DIContainer.shared.addModule(MovieDetailsModuleDIContainer())
DIContainer.shared.registerModules()

// Resolving a dependency
let viewModel = DIContainer.shared.resolve(MovieViewModel.self)
```

Each feature module implements `ModuleRegistration` and registers its own service, repository, use case, and view model bindings. The `MovieViewModel` is registered with `.container` scope (singleton) so list state is preserved when navigating back from details.

---

## Tech Stack

| Technology | Usage |
|---|---|
| SwiftUI | All UI screens |
| Combine | Reactive state binding in ViewModels |
| Swift Concurrency (async/await) | All network and database calls |
| Core Data | Local persistence and offline caching |
| Swift Package Manager | Feature-based modularization |
| TMDB REST API | Movie data source |
| Kingfisher | Remote image loading |
| XCTest | Unit testing |

---

## Testing

Each feature package contains its own test target:

- **MovieListFeatureTests** — MovieViewModelTests, MovieUseCaseTests, MovieRepositoryTests, MoviesServiceTests, MoviesLocalServiceManagerTests
- **MovieDetailsFeatureTests** — MovieDetailsViewModelTests, MovieDetailsUseCaseTests, MovieDetailsCoordinatorTests

Tests follow the **Given-When-Then** pattern with spy objects replacing real dependencies. All ViewModel tests use `@MainActor` to match production isolation.

---

## Project Structure

```
JahezTask/
├── JahezTask.xcodeproj
├── JahezTask/                        ← App target (3 files only)
│   ├── Application/JahezTaskApp.swift
│   ├── Coordinator/AppCoordinator.swift
│   ├── Coordinator/AppRoute.swift
│   └── Resources/Assets.xcassets
├── JahezTaskTests/
├── JahezTaskUITests/
└── Packages/
    ├── CommonModule/
    ├── NetworkingKit/
    ├── PersistenceKit/
    ├── MovieListFeature/
    └── MovieDetailsFeature/
```
