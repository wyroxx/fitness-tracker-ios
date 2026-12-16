protocol ProfileRepository {
    func getProfileOverview() async throws -> ProfileOverview
    func getStrengthProgress(exerciseId: Int) async throws -> StrengthProgress
    func askCoach(question: String) async throws -> String
}
