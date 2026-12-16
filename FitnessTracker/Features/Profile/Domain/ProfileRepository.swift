protocol ProfileRepository {
    func getProfileOverview() async throws -> ProfileOverview
    func getStrengthProgress(exerciseId: Int) async throws -> StrengthProgress
    func getCoachInsight() async throws -> CoachInsight
    func askCoach(question: String) async throws -> String
}
