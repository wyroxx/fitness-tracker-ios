protocol ProfileRepository {
    func getProfileOverview() async throws -> ProfileOverview
    func askCoach(question: String) async throws -> String
}
