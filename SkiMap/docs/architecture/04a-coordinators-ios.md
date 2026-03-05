# Coordinators in SwiftUI

### Component Types

| Component | Role |
|-----------|------|
| **Coordinator** | `@Observable` class owning navigation state, stores, and child coordinators |
| **Flow** | SwiftUI `View` that binds to coordinator state and builds screens |
| **Screen** | SwiftUI `View` representing a single page, receives store and emits events |

### Coordinator Definition

```swift
@MainActor
@Observable
final class BooksCoordinator: Coordinator {
    private let assembler: Assembler
    
    // Root screen store
    @ObservationIgnored
    lazy var root: BookListStore = {
        BookListStore(repository: resolver.resolve(BookRepository.self)!)
    }()
    
    // Navigation path holds stores, not domain objects
    enum Path: Hashable, Identifiable {
        case book(BookDetailStore)
        case author(AuthorDetailStore)
        
        var id: AnyHashable {
            switch self {
            case .book(let store): return store.id
            case .author(let store): return store.id
            }
        }
    }
    var path: [Path] = []
    
    // Navigation actions create stores
    func selectBook(_ book: Book.Item) {
        let store = BookDetailStore(repository: resolver.resolve(BookRepository.self)!, book: book)
        path.append(.book(store))
    }
    
    func handle(_ link: [String]) { /* deep link routing */ }
}
```

### State-Driven Navigation

Flow binds to coordinator and passes stores to screens:

```swift
struct BooksFlow: View {
    @Bindable var coordinator: BooksCoordinator
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            BookListScreen(
                store: coordinator.root,
                onSelectBook: { coordinator.selectBook($0) }
            )
            .navigationDestination(for: BooksCoordinator.Path.self) { path in
                switch path {
                case .book(let store):
                    BookDetailScreen(store: store, onEvent: { /* handle */ })
                case .author(let store):
                    AuthorDetailScreen(store: store)
                }
            }
        }
    }
}
```

### Structural backbone - Coordinator Composition

Owning child coordinators with lazy initialization:

```swift
@MainActor
@Observable
final class MainCoordinator: Coordinator {
    // ...
    @ObservationIgnored lazy var booksCoordinator: BooksCoordinator = {
        BooksCoordinator(parentAssembler: assembler)
    }()
    // ...
}
```

Owning mutually exclusive coordinators:

```swift
@MainActor
@Observable
final class AppCoordinator: Coordinator {
    // ...
    private(set) var currentFlow: Flow
    enum Flow {
        case auth(AuthCoordinator)
        case main(MainCoordinator)
    }
    // ...
}
```

Owning coordinators temporarily (modals):

```swift
@MainActor
@Observable
final class MainCoordinator: Coordinator {
    // ...
    enum Modal: Identifiable {
        case settings(SettingsCoordinator)
        var id: String {
            switch self {
            case .settings: return "settings"
            }
        }
    }
    var presentedModal: Modal?
    // ...
}
```
