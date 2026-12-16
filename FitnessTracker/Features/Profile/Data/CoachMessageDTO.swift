struct CoachMessageRequestDTO: Encodable {
    let question: String
    let timezone: String
    let locale: String
}

struct CoachMessageResponseDTO: Decodable {
    let answer: String
}
