# Dependency Injection with Swinject

Implementation of the DI pattern using [Swinject](https://github.com/Swinject/Swinject).

## Key Types

| Swinject Type | Role |
|---------------|------|
| `Container` | Stores registrations and resolves dependencies |
| `Assembly` | Protocol for grouping registrations |
| `Assembler` | Combines Assemblies and supports parent-child hierarchy |
| `Resolver` | Protocol for resolving dependencies |

## Assembly

Each feature defines an Assembly:

```swift
@MainActor
final class BooksAssembly: Assembly {
    func assemble(container: Container) {
        // Storage - Singleton for book data
        container.register(MemoryStorage<Book.State>.self) { _ in
            MemoryStorage(state: .init())
        }.inObjectScope(.container)
        
        // Repository - Singleton for the entire Books domain
        container.register(BookRepository.self) { r in
            BookRepository(
                network: r.resolve(HTTP.Client.self)!,
                store: r.resolve(MemoryStorage<Book.State>.self)!
            )
        }.inObjectScope(.container)
    }
}
```

## Coordinator Integration

Coordinators create a child Assembler with their feature's Assembly:

```swift
@MainActor
@Observable
final class BooksCoordinator: Coordinator {
    private let assembler: Assembler
    
    var resolver: Resolver {
        assembler.resolver
    }
    
    init(parentAssembler: Assembler) {
        self.assembler = Assembler(
            [BooksAssembly()],
            parent: parentAssembler
        )
    }
}
```

## Resolution in Flows

Coordinators own root stores; flows pass them to screens:

```swift
struct BooksFlow: View {
    @Bindable var coordinator: BooksCoordinator
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            BookListScreen(
                store: coordinator.root,
                onSelectBook: { coordinator.selectBook($0) }
            )
        }
    }
}
```

## Object Scopes

| Scope | Behavior |
|-------|----------|
| `.container` | Singleton within the container |
| `.transient` | New instance each resolution |
| `.graph` | Shared within a single resolution graph |
