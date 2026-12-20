import SwiftUI

struct MainView: View {
    let exerciseRepository: ExerciseRepository
    let muscleGroupRepository: MuscleGroupRepository
    let workoutRepository: WorkoutRepository
    let profileRepository: ProfileRepository
    let onLogout: () throws -> Void

    var body: some View {
        TabView {
            Tab("Workouts", systemImage: "dumbbell.fill") {
                NavigationStack {
                    WorkoutsView(
                        viewModel: WorkoutsViewModel(
                            workouts: [],
                            repository: workoutRepository
                        ),
                        muscleGroupsViewModel: MuscleGroupsViewModel(
                            repository: muscleGroupRepository
                        ),
                        exerciseRepository: exerciseRepository,
                        workoutRepository: workoutRepository
                    )
                }
            }

            Tab("Profile", systemImage: "person.fill") {
                NavigationStack {
                    ProfileView(
                        viewModel: ProfileViewModel(repository: profileRepository),
                        onLogout: onLogout
                    )
                }
            }
        }
    }
}
