import Foundation
import Observation

@Observable
@MainActor
final class ProfileViewModel {
    private let repository: ProfileRepository

    private(set) var overview: ProfileOverview?
    private(set) var isLoadingOverview = false
    private(set) var overviewError: String?
    private(set) var selectedStrengthExercise: StrengthExercise?
    private(set) var strengthRequestID = UUID()
    private(set) var strengthProgress: StrengthProgress?
    private(set) var strengthError: String?
    private(set) var coachState: CoachCardState = .insight(.loading)

    var showsCoachInsight: Bool {
        if case .insight = coachState { return true }
        return false
    }

    var isCoachLoading: Bool {
        if case .asking = coachState { return true }
        return false
    }

    init(repository: ProfileRepository) {
        self.repository = repository
    }

    func loadOverview() async {
        guard !isLoadingOverview else { return }

        isLoadingOverview = true
        overviewError = nil

        defer {
            isLoadingOverview = false
        }

        do {
            let updated = try await repository.getProfileOverview()
            overview = updated
            let exercises = updated.strengthExercises
            selectStrengthExercise(
                exercises.first { $0.id == selectedStrengthExercise?.id }
                    ?? exercises.first { $0.id == updated.defaultStrengthExerciseId }
                    ?? exercises.first
            )
        } catch is CancellationError {
            return
        } catch let error as URLError where error.code == .cancelled {
            return
        } catch {
            overviewError = error.localizedDescription
        }
    }
    
    func selectStrengthExercise(_ exercise: StrengthExercise?) {
        selectedStrengthExercise = exercise
        strengthProgress = nil
        strengthError = nil
        strengthRequestID = UUID()
    }

    func loadStrengthProgress(requestID: UUID) async {
        guard requestID == strengthRequestID, let exercise = selectedStrengthExercise else { return }
        do {
            let progress = try await repository.getStrengthProgress(exerciseId: exercise.id)
            guard !Task.isCancelled, requestID == strengthRequestID else { return }
            strengthProgress = progress
        } catch {
            guard !Task.isCancelled, requestID == strengthRequestID else { return }
            strengthError = error.localizedDescription
        }
    }

    func loadCoachInsight() async {
        guard case .insight(let insightState) = coachState else { return }
        if case .unavailable(_, let retryAt?) = insightState, retryAt > .now { return }
        coachState = .insight(.loading)
        do {
            while !Task.isCancelled && showsCoachInsight {
                let insight = try await repository.getCoachInsight()
                guard !Task.isCancelled, showsCoachInsight else { return }
                if insight.isStale || insight.status == .pending {
                    try await Task.sleep(for: .seconds(max(1, insight.retryAfterSeconds ?? 2)))
                    continue
                }
                switch insight.status {
                case .ready:
                    guard let text = insight.text, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    else { throw APIError.invalidResponse }
                    coachState = .insight(.ready(text))
                case .insufficientData:
                    coachState = .insight(.insufficientData)
                case .unavailable:
                    let retryAt = Date.now.addingTimeInterval(TimeInterval(insight.retryAfterSeconds ?? 0))
                    coachState = .insight(.unavailable("Coach recommendations are unavailable.",
                                                     retryAt: insight.error?.retryable == true ? retryAt : nil))
                case .pending:
                    continue
                }
                return
            }
        } catch {
            guard !Task.isCancelled, showsCoachInsight else { return }
            if case APIError.httpError(429, let seconds) = error {
                let retryAt = Date.now.addingTimeInterval(TimeInterval(seconds ?? 0))
                coachState = .insight(.unavailable("Coach request limit reached.", retryAt: retryAt))
            } else {
                coachState = .insight(.unavailable("Couldn’t load your recommendation.", retryAt: .now))
            }
        }
    }

    func askCoach(question: String) async {
        let question = question.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard (1...2000).contains(question.count), !isCoachLoading else { return }
        
        coachState = .asking
        
        do {
            let answer = try await repository.askCoach(question: question)
            try Task.checkCancellation()
            coachState = .answer(question: question, text: answer)
        } catch is CancellationError {
            coachState = .idle
        } catch let error as URLError where error.code == .cancelled {
            coachState = .idle
        } catch {
            coachState = .failure(error.localizedDescription)
        }
    }
}

enum CoachCardState {
    case insight(CoachInsightState)
    case idle
    case asking
    case answer(question: String, text: String)
    case failure(String)
}

enum CoachInsightState {
    case loading
    case ready(String)
    case insufficientData
    case unavailable(String, retryAt: Date?)
}
