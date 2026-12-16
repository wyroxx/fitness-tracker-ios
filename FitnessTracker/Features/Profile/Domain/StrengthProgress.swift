struct StrengthExercise: Decodable, Identifiable {
    let exerciseId: Int
    let name: String

    var id: Int { exerciseId }
}

struct StrengthProgress: Decodable {
    enum Status: String, Decodable {
        case ready
        case insufficientData = "insufficient_data"
        case noData = "no_data"
        case unsupported
    }

    struct Point: Decodable {
        let weekStart: String
        let estimated1RmKg: Double?
    }

    struct Change: Decodable {
        let percent: Double
    }

    let status: Status
    let points: [Point]
    let change: Change?
}
