# Sharing Data

## Overview

Data is shared across screens using the **Repository** pattern.

Repositories act as the single source of truth for domain data:
- Stores **read** from repositories (via accessors), or directly from its `Storage`
- Stores **initiate** data mutations, via exposed async functions
- Repositories **own** the data and notify observers on changes

```
┌─────────────┐      ┌─────────────┐
│   Store A   │      │   Store B   │
│  (Screen A) │      │  (Screen B) │
└──────┬──────┘      └──────┬──────┘
       │ observes           │ observes
       ▼                    ▼
┌─────────────────────────────────────┐
│            REPOSITORY               │
│   - accessors (read)                │
│   - mutator functions (write)       │
│   - maps DTOs → Domain Objects      │
└──────────────────┬──────────────────┘
                   │ delegates persistence
                   ▼
┌─────────────────────────────────────┐
│             STORAGE                 │
│      holds State Container          │
└─────────────────────────────────────┘
```

## Components

### Repository

Facade for a specific domain's data operations.

- Provides **accessors** for reading current data
- Provides **async methods** for performing network/database operations
- **Maps** DTOs to Domain Objects, hiding network specific types, and only exposing Domain Objects as stored data or returned data
- Observable — stores can react to data changes

### Storage

Abstract storage layer injected into repositories.

- Holds a Domain Objects
- Provides a method for state updates
- Observable — changes can be observed by stores
- Swappable implementations (memory, disk, etc.)

### Network

Abstract HTTP client injected into repositories.

- Protocol-based for testability
- Handles request/response cycle
- Returns type decoded responses (tpyically given DTOs)
- Throws typed errors for failure cases

### Accessors

Computed properties exposing stored data.

- Read-only views into storage state
- Return Domain Objects, not DTOs

### Mutator Methods

Async methods CRUD methods.

- Perform network/database calls
- Map DTOs to Domain Objects
- Typically don't return data
