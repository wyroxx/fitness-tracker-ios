protocol WorkoutRepository {
    func getWorkouts() async throws -> [Workout]
    func createWorkout(_ workout: WorkoutDraft) async throws
    func deleteWorkout(id: Int) async throws
}
