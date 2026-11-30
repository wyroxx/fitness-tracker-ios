import Foundation
import Observation

@Observable
@MainActor
final class ProfileViewModel {
    private let repository: ProfileRepository

    private(set) var overview: ProfileOverview?
    private(set) var isLoadingOverview = false
    private(set) var overviewError: String?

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
            overview = try await repository.getProfileOverview()
        } catch is CancellationError {
            return
        } catch let error as URLError where error.code == .cancelled {
            return
        } catch {
            overviewError = error.localizedDescription
        }
    }
}
