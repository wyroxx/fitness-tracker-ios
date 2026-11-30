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
}
