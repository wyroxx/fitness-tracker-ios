import Foundation
import Observation

@MainActor
@Observable
final class WorkoutExerciseEditorViewModel {
    struct SetRow: Identifiable {
        let id = UUID()
        var set: WorkoutSet
    }

    let exercise: WorkoutExercise
    var rows: [SetRow]
    private var didAttemptSave = false

    init(exercise: WorkoutExercise) {
        self.exercise = exercise
        rows = exercise.sets.map { SetRow(set: $0) }
    }

    var canRemoveSet: Bool { rows.count > 1 }

    func addSet() {
        guard rows.count < 6 else { return }
        rows.append(SetRow(set: WorkoutSet(setNumber: rows.count + 1)))
    }

    func removeSet(id: UUID) {
        guard canRemoveSet, let index = rows.firstIndex(where: { $0.id == id }) else { return }
        rows.remove(at: index)
        for i in index..<rows.count {
            let set = rows[i].set
            rows[i].set = WorkoutSet(setNumber: i + 1, weight: set.weight, reps: set.reps)
        }
    }

    var validationMessage: String? {
        guard didAttemptSave else { return nil }
        if rows.isEmpty { return "Add at least one set." }
        for row in rows {
            let set = row.set
            switch set.validationError {
            case .missingReps:
                return "Enter reps for set \(set.setNumber)."
            case .invalidReps:
                return "Enter valid number of reps."
            case .invalidWeight:
                return "Enter valid weight."
            case nil:
                continue
            }
        }
        return nil
    }

    func validatedExercise() -> WorkoutExercise? {
        didAttemptSave = true
        guard validationMessage == nil else { return nil }
        return WorkoutExercise(id: exercise.id, name: exercise.name, sets: rows.map(\.set))
    }
}
