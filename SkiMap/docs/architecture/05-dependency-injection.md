# Dependency Injection

## Service Locator Pattern

Each coordinator owns a service locator (container) that:

- Registers and resolves dependencies for its feature
- Has a lifecycle matching the coordinator (and thus the user journey)
- Can resolve dependencies from parent containers

## Mirroring Coordinator Hierarchy

The container hierarchy mirrors the coordinator tree:

```
AppCoordinator
│   └── (App Container - contains app-wide services, such as: AuthModel, HTTPClient)
│
├── AuthCoordinator
│       └── (Auth Container - inherits App Container)
│
└── MainCoordinator
        └── (Main Container - inherits App Container)
        │
        └── BooksCoordinator
                └── (Books Container - inherits Main Container, flow specific services: BookRepository, MemoryStorage)
```

Child containers inherit from parent containers, enabling:

- **Shared services**: App-wide dependencies (e.g., HTTPClient) registered once, available everywhere
- **Feature isolation**: Feature-specific dependencies scoped to the feature
- **Lazy loading**: Child containers created only when the feature is accessed

## Feature-Specific Registrations

Each feature defines its own registrations. The coordinator:

1. Receives the parent container
2. Creates a child container with feature-specific registrations
3. Exposes the container for dependency lookup

## Benefits

- **Scoped lifecycles**: Dependencies live as long as the user journey
- **Testability**: Swap containers for mocks
- **Modularity**: Features declare their own dependencies without affecting others
