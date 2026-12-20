struct Workout: Decodable, Identifiable {
    let id: Int
    let title: String
    let startedAt: String
    let exercises: [WorkoutExercise]
}

struct WorkoutDraft: Encodable {
    let title: String
    let startedAt: String
    let exercises: [WorkoutExercise]
}
