## Project Context
The project is a native iOS fitness tracking application built with SwiftUI. The app communicates with a separate backend with a REST API.
The application provides:
- User authentication and session management.
- Exercise browsing by muscle group.
- Workout logging and workout history.
- Personal workout statistics.
- Estimated one-repetition maximum (1RM) tracking.
- Muscle group distribution analytics.
- AI-powered fitness coaching and personalized insights.
## Tech Stack
- Swift
- SwiftUI
- Observation framework (@Observable)
- Swift Concurrency (async/await)
- URLSession
- Swift Charts
- KeychainAccess
- REST API with JWT authentication
## Project Structure
The project follows a feature-based MVVM architecture with separation into Data, Domain, and Presentation layers. Data - DTOs, repository implementations, API requests. Domain - domain models and business logic. Presentation - Views, ViewModels, UI state.
```
FitnessTracker/
├── App/
│   ├── FitnessTrackerApp.swift
│   ├── MainView.swift
│   ├── RootView.swift
│   └── SessionStore.swift
│
├── Core/
│   ├── APIClient.swift
│   └── APIError.swift
│
├── Features/
│   ├── Auth/
│   │   ├── Data/
│   │   ├── Domain/
│   │   └── Presentation/
│   │
│   ├── Exercises/
│   ├── MuscleGroups/
│   ├── Profile/
│   └── Workouts/
│
└── Assets.xcassets
```
## Architectural Rules
- Follow the MVVM pattern and layered architecture.
- Keep views declarative and free of networking and business logic.
- View models manage presentation state and user interactions.
- Repositories handle data retrieval and DTO-to-domain mapping.
- All network requests must go through the shared APIClient.
- Keep feature-specific code inside its corresponding module.
- Prefer dependency injection over creating dependencies directly inside views or view models.
- Reuse existing components if necessary and split large views into smaller ones if reasonable.
## Agent Constraints
- Get developer approval before making significant architectural changes.
- Do not remove existing functionality without approval.
- Do not run `git commit` and `git push`.
- Do not modify unrelated files or perform unnecessary refactoring.
- Do not introduce new dependencies without approval.
- Report any known issues and unverified changes.
- Do not change existing API contracts.
- Do not change existing UI, ask for permission when implementing new UI
