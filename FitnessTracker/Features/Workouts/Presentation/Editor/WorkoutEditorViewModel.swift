import Observation
import Foundation

@Observable
@MainActor
final class WorkoutEditorViewModel {
    struct ExerciseRow: Identifiable {
        let id = UUID()
        let exercise: WorkoutExercise
    }

    private let repository: WorkoutRepository
    private let startedAt = Date()

    var title = ""
    private(set) var rows: [ExerciseRow] = []
    private(set) var isSaving = false
    private(set) var error: Error?

    init(repository: WorkoutRepository) {
        self.repository = repository
    }

    func addExercise(_ exercise: WorkoutExercise) {
        guard !isSaving else { return }
        rows.append(ExerciseRow(exercise: exercise))
    }

    func removeExercise(id: UUID) {
        guard !isSaving else { return }
        rows.removeAll { $0.id == id }
    }

    var canSave: Bool {
        !isSaving && !rows.isEmpty
            && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && rows.allSatisfy { row in
                !row.exercise.sets.isEmpty && row.exercise.sets.allSatisfy { $0.validationError == nil }
            }
    }

    func save() async -> Bool {
        guard canSave else { return false }
        isSaving = true
        error = nil
        defer { isSaving = false }

        let workout = WorkoutDraft(
            title: title,
            startedAt: ISO8601DateFormatter().string(from: startedAt),
            exercises: rows.map(\.exercise)
        )

        do {
            try await repository.createWorkout(workout)
            return true
        } catch {
            self.error = error
            return false
        }
    }
}
