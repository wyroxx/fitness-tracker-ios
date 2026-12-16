struct ProfileOverview {
    let strengthExercises: [StrengthExercise]
    let defaultStrengthExerciseId: Int?
    let summary: WorkoutSummary
    let muscleDistribution: MuscleDistribution
}

struct WorkoutSummary {
    let workoutsCount: Int
    let setsCount: Int
    let volumeKg: Double
}

struct MuscleDistribution {
    let items: [MuscleShare]
}

struct MuscleShare: Identifiable {
    let id: Int
    let name: String
    let share: Double
}
