# Sharing Data on iOS

## Overview

On iOS, repositories use Swift's `@Observable` macro for reactivity.

Stores observe repository data using async streams and react by sending intents to themselves.

```
Store.init
    │
    └─ observeRepository()
           │
           └─ for await data in stream { send(.dataChanged(data)) }
```

## Components

### State Container

Nested struct within domain namespace.

```swift
extension Book {
    struct State {
        var list: [Book.Item] = []
        var details: [Book.Id: Book.Detailed] = [:]
    }
}
```

### Repository

Observable class with storage and network dependencies.

```swift
@MainActor
@Observable
final class BookRepository {
    private let network: HTTP.Client
    private let storage: any Storage<Book.State>
    
    // Accessors
    var books: [Book.Item] {
        storage.state.list
    }
    
    // Mutator methods
    func fetchBooks() async throws {
        let response = try await network.request(/*...*/)
        let books = response.body.results.map { Self.map($0) }
        storage.modify { $0.list = books }
    }
    
    // DTO → Domain mapping
    private static func map(_ dto: API.Book) -> Book.Item { /*...*/ }
}
```

### Store Observation

Stores observe repository changes via async streams.

```swift
@Store
@MainActor
final class BookListStore {
    private var repository: BookRepository!
    
    convenience init(repository: BookRepository) {
        self.init(initialState: .init())
        self.repository = repository
        observeRepository()
    }
    
    private func observeRepository() {
        Task { @MainActor [weak self] in
            let stream = Observations({ [weak self] () -> [Book.Item]? in
                guard let self else { return nil }
                return self.repository.books
            }).compactMap { $0 }
            for await books in stream {
                guard let self else { break }
                self.send(.booksChanged(books))
            }
        }
    }
}
```
