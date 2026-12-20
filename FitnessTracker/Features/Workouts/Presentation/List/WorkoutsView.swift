import SwiftUI

struct WorkoutsView: View {
    @State private var viewModel: WorkoutsViewModel
    @State private var isWorkoutEditorPresented = false
    @State private var revealedWorkoutID: Int?
    @State private var workoutToDelete: Workout?

    let muscleGroupsViewModel: MuscleGroupsViewModel
    let exerciseRepository: ExerciseRepository
    let workoutRepository: WorkoutRepository

    init(
        viewModel: WorkoutsViewModel,
        muscleGroupsViewModel: MuscleGroupsViewModel,
        exerciseRepository: ExerciseRepository,
        workoutRepository: WorkoutRepository
    ) {
        _viewModel = State(initialValue: viewModel)
        self.muscleGroupsViewModel = muscleGroupsViewModel
        self.exerciseRepository = exerciseRepository
        self.workoutRepository = workoutRepository
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 32)
                } else if let error = viewModel.error {
                    VStack(spacing: 12) {
                        Text("Failed to load workouts")
                            .font(.headline)
                        Text(error.localizedDescription)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            Task {
                                await viewModel.load()
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 32)
                } else if viewModel.workouts.isEmpty {
                    Text("No workouts yet")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 32)
                } else {
                    ForEach(viewModel.workouts) { workout in
                        SwipeableWorkoutCard(workout: workout, revealedWorkoutID: $revealedWorkoutID) {
                            workoutToDelete = workout
                        }
                        .disabled(viewModel.deletingWorkoutID != nil)
                        .opacity(viewModel.deletingWorkoutID == workout.id ? 0.5 : 1)
                        .transition(.opacity.combined(with: .move(edge: .leading)))
                    }
                }
            }
            .padding()
            .animation(.snappy(duration: 0.25), value: viewModel.workouts.map(\.id))
        }
        .alert("Delete workout?", isPresented: Binding(
            get: { workoutToDelete != nil },
            set: { if !$0 { workoutToDelete = nil } }
        ), presenting: workoutToDelete) { workout in
            Button("Delete", role: .destructive) {
                revealedWorkoutID = nil
                Task { await viewModel.deleteWorkout(id: workout.id) }
            }
            Button("Cancel", role: .cancel) {
                revealedWorkoutID = nil
            }
        } message: { workout in
            Text("“\(workout.title)” will be permanently deleted.")
        }
        .alert("Couldn’t delete workout", isPresented: $viewModel.deletionFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your workout is still in the list. Please try again.")
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("My Trainings")
                    .font(.system(size: 22, weight: .semibold))
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    revealedWorkoutID = nil
                    isWorkoutEditorPresented = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add workout")
                .disabled(viewModel.deletingWorkoutID != nil)
            }
        }
        .task {
            await viewModel.load()
        }
        .sheet(isPresented: $isWorkoutEditorPresented) {
            WorkoutEditorView(
                viewModel: WorkoutEditorViewModel(repository: workoutRepository),
                muscleGroupsViewModel: muscleGroupsViewModel,
                exerciseRepository: exerciseRepository,
                onSaved: {
                    isWorkoutEditorPresented = false
                    Task {
                        await viewModel.load(force: true)
                    }
                }
            )
            .presentationBackground(.white)
            .presentationDetents([.medium, .large])
        }
    }
}
