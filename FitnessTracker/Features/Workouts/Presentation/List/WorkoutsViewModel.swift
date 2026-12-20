import Observation

@MainActor
@Observable
final class WorkoutsViewModel {
    private let repository: WorkoutRepository

    var workouts: [Workout] = []
    var isLoading: Bool = false
    var error: Error?
    private(set) var deletingWorkoutID: Int?
    var deletionFailed = false

    init(workouts: [Workout], repository: WorkoutRepository) {
        self.workouts = workouts
        self.repository = repository
    }

    func deleteWorkout(id: Int) async {
        guard !isLoading, deletingWorkoutID == nil,
              workouts.contains(where: { $0.id == id }) else { return }

        deletingWorkoutID = id
        deletionFailed = false
        defer { deletingWorkoutID = nil }

        do {
            try await repository.deleteWorkout(id: id)
            workouts.removeAll { $0.id == id }
        } catch {
            deletionFailed = true
        }
    }

    func load(force: Bool = false) async {
        guard !isLoading, deletingWorkoutID == nil else { return }
        guard force || workouts.isEmpty else {
            return
        }

        isLoading = true
        error = nil

        do {
            workouts = try await repository.getWorkouts()
        } catch {
            self.error = error
        }

        isLoading = false
    }
}
