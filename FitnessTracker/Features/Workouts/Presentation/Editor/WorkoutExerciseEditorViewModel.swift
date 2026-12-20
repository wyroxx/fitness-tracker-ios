import Observation

@MainActor
@Observable
final class WorkoutExerciseEditorViewModel {
    let exercise: WorkoutExercise
    var sets: [WorkoutSet]
    private var didAttemptSave = false

    init(exercise: WorkoutExercise) {
        self.exercise = exercise
        sets = exercise.sets
    }

    func addSet() {
        guard sets.count < 6 else { return }
        sets.append(WorkoutSet(setNumber: sets.count + 1))
    }

    var validationMessage: String? {
        guard didAttemptSave else { return nil }
        if sets.isEmpty { return "Add at least one set." }
        for set in sets {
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
        return WorkoutExercise(id: exercise.id, name: exercise.name, sets: sets)
    }
}
