# Arc - Fitness Tracker

## Overview
Arc is a native iOS app for logging workouts and tracking personal progress. Built with SwiftUI to help you build strength. 
The app follows the MVVM pattern with a feature-first architecture and communicates with a backend through a REST API.

## Screenshots
<p align="center">
  <img src="screenshots/login.png" width="23%">
  <img src="screenshots/trainings.png" width="23%">
  <img src="screenshots/muscle_groups.png" width="23%">
  <img src="screenshots/exercises.png" width="23%">
</p>

<p align="center">
  <img src="screenshots/sets.png" width="23%">
  <img src="screenshots/editor.png" width="23%">
  <img src="screenshots/profile_1.png" width="23%">
  <img src="screenshots/profile_2.png" width="23%">
</p>

## Features
- **Workout logging** — create workouts and record exercises, sets, repetitions, and weights.
- **Workout history** — browse previously saved training sessions.
- **Exercise library** — discover exercises organized by muscle group.
- **Weekly overview** — track workout frequency, total sets, and training volume.
- **Strength progress** — visualize estimated one-repetition maximum (1RM) over time.
- **Muscle balance** — visualize training distribution across muscle groups.
- **AI Coach** — receive personalized training insights and ask questions based on workout history.
- **Authentication** — account registration, login, and session restoration.

## Tech Stack

- **Language:** Swift
- **UI:** SwiftUI, Swift Charts
- **State Management:** Observation (@Observable)
- **Concurrency:** async/await
- **Networking:** URLSession, REST API, Codable
- **Authentication:** JWT, KeychainAccess
- **Dependency Management:** Swift Package Manager

## Architecture

The app follows a feature-first MVVM architecture with separation into Data, Domain, and Presentation layers. SwiftUI views observe ViewModels using the Observation framework, while repositories abstract data access and handle DTO-to-domain mapping. 
Networking is centralized in a shared APIClient built with URLSession and async/await, providing request execution, response decoding, and error handling. 
Authentication is based on JWT access and refresh tokens stored in Keychain, with automatic token refresh and coordination of concurrent refresh requests.
Dependencies are provided through dependency injection, while SessionStore manages the global authentication state.

### Project Structure

```text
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
└── Assets.xcassets/
```

## Installation

1. Clone the iOS and backend repositories:

  ```bash
  git clone https://github.com/wyroxx/fitness-tracker-ios.git
  git clone https://github.com/wyroxx/fitness-tracker-backend.git
  ```

2. Follow the instructions in the backend [README.md](https://github.com/wyroxx/fitness-tracker-backend) to start it.

3. Open `FitnessTracker.xcodeproj` in Xcode.

4. Wait for Swift Package Manager to resolve dependencies.

5. Select an iOS Simulator or a physical device.

6. Build and run the application (`Cmd + R`).
