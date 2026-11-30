# Fitness Tracker
A native iOS application for logging strength training, tracking workouts, and understanding training progress.
Built with Swift and SwiftUI, with a feature-based architecture and a REST API integration.

## Screenshots

<p align="center">
  <img src="screenshots/history.png" width="30%">
  <img src="screenshots/groups.png" width="30%">
  <img src="screenshots/arms.png" width="30%">
</p>

<p align="center">
  <img src="screenshots/sets.png" width="30%">
  <img src="screenshots/profile.png" width="30%">
  <img src="screenshots/profile_more.png" width="30%">
</p>

## Features
- **Workout logging** — create workouts and record exercises, sets, repetitions, and weights.
- **Workout history** — browse previously saved training sessions.
- **Exercise library** — discover exercises organized by muscle group.
- **Authentication** — account registration, login, and session restoration.
- **Backend integration** — retrieve and save training data through a REST API.

## Tech Stack

| Technology | Purpose |
| --- | --- |
| Swift | Application development |
| SwiftUI | Declarative user interface |
| Observation (`@Observable`) | View model state management |
| Swift Concurrency | Asynchronous operations with `async/await` |
| URLSession | HTTP networking |
| Codable | JSON encoding and decoding |
| KeychainAccess | Secure token storage |
| Swift Package Manager | Dependency management |

### Project Structure

```text
FitnessTracker/
├── App/
├── Core/
└── Features/
    ├── Auth/
    ├── Exercises/
    ├── MuscleGroups/
    ├── Profile/
    └── Workouts/
        ├── Data/
        ├── Domain/
        └── Presentation/
```

## Technical Highlights

### Authentication and Token Refresh

The application uses access and refresh tokens stored in the iOS Keychain. Authenticated requests attach a bearer token. When a request receives an HTTP 401 response, the API client refreshes the session and retries the original request once.

`TokenRefreshCoordinator` shares an in-flight refresh task between concurrent requests. It also checks whether the rejected access token has already been replaced, avoiding redundant refresh requests.

### Networking

A shared `APIClient` provides generic, type-safe request methods, centralized HTTP error handling, and automatic conversion between snake_case JSON keys and Swift property names.

### Dependency Injection

Repositories are injected through protocols, keeping view models independent of concrete networking implementations and making them easier to test in isolation.

## Getting Started

### Requirements

- Xcode with the iOS 26.2 SDK or newer
- iOS 26.2 or newer simulator or device
- A running, compatible backend API

### Setup

1. Clone the repository:

   ```bash
   git clone https://github.com/wyroxx/fitness-tracker-ios.git
   cd fitness-tracker-ios
   open FitnessTracker.xcodeproj
   ```

2. Allow Xcode to resolve Swift Package Manager dependencies.
3. Configure the backend URL in `FitnessTracker/App/FitnessTrackerApp.swift`. The current default is `http://localhost:8080`.
4. Select an iOS simulator or device and build and run the application.

For a physical device, use a backend address reachable from the device instead of `localhost`. A compatible backend must be running for authentication and workout synchronization to work.
