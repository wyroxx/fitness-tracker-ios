struct ProfileOverviewDTO: Decodable {
    let strengthExercises: [StrengthExercise]?
    let defaultStrengthExerciseId: Int?
    let summary: WorkoutSummaryDTO
    let muscleDistribution: MuscleDistributionDTO

    func toDomain() -> ProfileOverview {
        ProfileOverview(
            strengthExercises: strengthExercises ?? [],
            defaultStrengthExerciseId: defaultStrengthExerciseId,
            summary: WorkoutSummary(
                workoutsCount: summary.workoutsCount,
                setsCount: summary.setsCount,
                volumeKg: summary.volumeKg
            ),
            muscleDistribution: MuscleDistribution(
                items: muscleDistribution.items.map {
                    MuscleShare(
                        id: $0.muscleGroupId,
                        name: $0.name,
                        share: $0.relativeLoad
                    )
                }
            )
        )
    }
}

struct WorkoutSummaryDTO: Decodable {
    let workoutsCount: Int
    let setsCount: Int
    let volumeKg: Double
}

struct MuscleDistributionDTO: Decodable {
    let items: [MuscleShareDTO]
}

struct MuscleShareDTO: Decodable {
    let muscleGroupId: Int
    let name: String
    let relativeLoad: Double
}
