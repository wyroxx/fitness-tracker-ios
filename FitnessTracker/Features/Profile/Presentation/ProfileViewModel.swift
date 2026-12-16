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
    private(set) var coachMessageState: CoachMessageState = .idle
    
    var isCoachLoading: Bool {
        if case .loading = coachMessageState {
            return true
        }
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

    func askCoach(question: String) async {
        let question = question.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard (1...2000).contains(question.count), !isCoachLoading else { return }
        
        coachMessageState = .loading
        
        do {
            let answer = try await repository.askCoach(question: question)
            try Task.checkCancellation()
            coachMessageState = .success(answer)
        } catch is CancellationError {
            coachMessageState = .idle
        } catch let error as URLError where error.code == .cancelled {
            coachMessageState = .idle
        } catch {
            coachMessageState = .failure(error.localizedDescription)
        }
    }
}

enum CoachMessageState {
    case idle
    case loading
    case success(String)
    case failure(String)
}
