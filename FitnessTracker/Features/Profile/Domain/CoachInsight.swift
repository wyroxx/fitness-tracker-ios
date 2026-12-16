struct CoachInsight: Decodable {
    enum Status: String, Decodable {
        case pending, ready, unavailable
        case insufficientData = "insufficient_data"
    }

    struct Problem: Decodable {
        let retryable: Bool
    }

    let status: Status
    let text: String?
    let isStale: Bool
    let retryAfterSeconds: Int?
    let error: Problem?
}
