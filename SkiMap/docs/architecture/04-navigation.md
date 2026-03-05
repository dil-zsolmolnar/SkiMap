# Navigation

## The Coordinator Pattern

A Coordinator is the implementation of a user journey. Its lifecycle matches the journey it represents — created when the journey begins, deallocated when it ends.

```
┌─────────────────────────────────────────────────────────┐
│                     COORDINATOR                         │
│         owns navigation state, creates screens          │
└────────────┬───────────────┬───────────────┬────────────┘
             │ creates       │ creates       │ creates
             │ +listens      │ +listens      │ +listens             
             ▼               ▼               ▼
        ┌─────────┐    ┌─────────┐    ┌─────────┐
        │ Screen  │    │ Screen  │    │ Screen  │
        │   A     │    │   B     │    │   C     │
        └─────────┘    └─────────┘    └─────────┘
```

A feature module is typically implemented using a single coordinator.

### Orchestrates navigation
Owns and manages navigation state (paths, modals, tabs) and decides transitions

### Screen isolation
- Screens or views implement a segment of a user journey, the pattern focuses on isolating them from eachother (technically and semantically), to enable by-design reusability
- Screens or views are created by the Coordinator, and they expose events for the Coordinator to listen, about their job being done or other event that requires out of context action (such as item selected for opening)

Screens do not call navigation methods imperatively. Instead:

1. Screen emits an event (e.g., "item selected")
2. Coordinator receives the event
3. Coordinator decides the navigation response

This keeps screens reusable and navigation logic centralized.

### Service scope

As the lifecycle of the Coordinator matches the user journey, it creates a valid scope for services to live the same lifecycle. Achieved by making the service locator container retained by the coordinator.

Typical examples of such components:
- Repostories 

### Structural backbone

Coordinators can be composed, forming a tree-structure that corresponds to the user journeys available in the app.

The application entrypoint typically contains a single coordinator, branching out into multiple ones in a lazily initialized manner.

Coordinators may not communicate directly, and they must not form circular references. Out of contexts requests are done by exposing events for the parent coordinator to handle.

Child coordinators are retained in various ways, that corresponds to the user journeys. Examples:
- retained in a mutally exclusive manner, implementing mutually exclusive flows (for example: user is either in the authentication flow, or within the authenticated flow)
- retained plainly as field, as the app structure requires that (for example: an authenticated flow, hosting child coordinators on a tab layout, the layout requires the existence of all children at the same time)
- retained in an optinal manner (for example: a child coordinator displayed as modal, tpyically only needs to live while the modal is on display)
- retained as lazy where possible

### Deep linking

Receives external URLs and handles them by modifying the navigation state, to route the user to the appropriate destination within its scope.

May intialize child coordinators and pass the link to them for handling, resuling in a cascading deep link processing.
