struct WorkoutRepositoryImpl: WorkoutRepository {
    private let apiClient: APIClient
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    func getWorkouts() async throws -> [Workout] {
        try await apiClient.get("/trainings")
    }

    func createWorkout(_ workout: WorkoutDraft) async throws {
        let request = CreateWorkoutRequest(
            title: workout.title,
            startedAt: workout.startedAt,
            sessions: [workout]
        )
        let _: IgnoredResponse = try await apiClient.post("/trainings", body: request)
    }

    func deleteWorkout(id: Int) async throws {
        try await apiClient.delete("/trainings/\(id)")
    }
}
