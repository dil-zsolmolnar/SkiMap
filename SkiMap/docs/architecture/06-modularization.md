# Modularization

This document describes the feature module pattern used to organize the application into self-contained, cohesive units.

## Feature Modules

A feature module is a self-contained unit representing a user-facing feature or capability. Each module:

- Encapsulates its own navigation, state, and dependencies
- Can be developed and tested in isolation
- May require one or more shared modules

Examples: Authentication, Books, Settings, etc...

### Packaging

As of the current state, modules are semantical only, so no separate compilation unit (such as: a Swift Package) exists for them.

A semantic module is basically a directory, with all the necessary components inside.

### Content

A typical feature module consists of the following component types:

- Coordinator - a top level service that orchestrates the user journey
- Dependency Injection container - a service locator, owned by the coordinator
- Services - components that typically manage data, store data, or perform feature-set specific operations
- Screens/View implementations

### Folder Structure

```
Feature/
├── Domain/           # Repository, State Container, domain-specific types
├── Journey/          # Coordinator, Flow, Assembly
└── Screens/
    └── Screen Name/  # Store, Reducer, Screen (View)
```

### Communication Between Features

Features do not communicate directly with each other. Instead:

- Child coordinators emit events or completion signals to their parent
- Parent coordinators decide how to respond (e.g., switch tabs, present another feature)
- Shared state lives in a common ancestor's container and is passed down
