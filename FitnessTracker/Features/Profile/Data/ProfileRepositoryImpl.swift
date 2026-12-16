import Foundation

struct ProfileRepositoryImpl: ProfileRepository {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func getProfileOverview() async throws -> ProfileOverview {
        var components = URLComponents()
        components.path = "/profile/overview"
        components.queryItems = [URLQueryItem(name: "timezone", value: TimeZone.current.identifier)]
        guard let endpoint = components.string else { throw APIError.invalidURL }
        let dto: ProfileOverviewDTO = try await apiClient.get(endpoint)
        return dto.toDomain()
    }
    
    func getStrengthProgress(exerciseId: Int) async throws -> StrengthProgress {
        var components = URLComponents()
        components.path = "/profile/strength-progress"
        components.queryItems = [
            URLQueryItem(name: "exercise_id", value: String(exerciseId)),
            URLQueryItem(name: "timezone", value: TimeZone.current.identifier)
        ]
        guard let endpoint = components.string else { throw APIError.invalidURL }
        return try await apiClient.get(endpoint)
    }

    func getCoachInsight() async throws -> CoachInsight {
        var components = URLComponents()
        components.path = "/profile/coach/insight"
        components.queryItems = [
            URLQueryItem(name: "timezone", value: TimeZone.current.identifier),
            URLQueryItem(name: "locale", value: "en")
        ]
        guard let endpoint = components.string else { throw APIError.invalidURL }
        return try await apiClient.get(endpoint)
    }

    func askCoach(question: String) async throws -> String {
        let body = CoachMessageRequestDTO(
            question: question,
            timezone: TimeZone.current.identifier,
            locale: "en"
        )
        let dto: CoachMessageResponseDTO = try await apiClient.post(
            "/profile/coach/messages",
            body: body
        )
        return dto.answer
    }
}
