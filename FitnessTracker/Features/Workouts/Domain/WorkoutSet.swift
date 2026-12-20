import Foundation

struct WorkoutSet: Codable {
    let setNumber: Int
    var weight: Double?
    var reps: Int?

    enum ValidationError {
        case missingReps
        case invalidReps
        case invalidWeight
    }

    var validationError: ValidationError? {
        guard let reps else { return .missingReps }
        guard (1...100).contains(reps) else { return .invalidReps }
        if let weight, !(1.0...500.0).contains(weight) { return .invalidWeight }
        return nil
    }

    var displayText: String {
        let repetitions = reps.map(String.init) ?? "—"
        guard let weight, weight != 0 else {
            return "Set \(setNumber): \(repetitions)"
        }
        let roundedWeight = (weight * 10).rounded() / 10
        let load = String(format: "%g", roundedWeight)
        return "Set \(setNumber): \(load) kg × \(repetitions)"
    }
}
