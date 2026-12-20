import SwiftUI

struct WorkoutExerciseEditorView: View {
    @State private var viewModel: WorkoutExerciseEditorViewModel
    let onSave: (WorkoutExercise) -> Void
    let onCancel: () -> Void

    init(
        exercise: WorkoutExercise,
        onSave: @escaping (WorkoutExercise) -> Void,
        onCancel: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: WorkoutExerciseEditorViewModel(exercise: exercise))
        self.onSave = onSave
        self.onCancel = onCancel
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(viewModel.exercise.name)
                    .font(.system(size: 20, weight: .medium))
                Spacer()
                Button {
                    onCancel()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                }
            }
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible())
                ],
                spacing: 10
            ) {
                ForEach($viewModel.rows) { $row in
                    WorkoutSetCard(set: $row.set, canRemove: viewModel.canRemoveSet) { [id = row.id] in
                        viewModel.removeSet(id: id)
                    }
                }
            }
            HStack(spacing: 60) {
                Button("Add set", action: viewModel.addSet)

                Button("Save") {
                    if let exercise = viewModel.validatedExercise() {
                        onSave(exercise)
                    }
                }
                .foregroundStyle(.white)
                .padding(EdgeInsets(top: 10, leading: 18, bottom: 10, trailing: 18))
                .background(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 51 / 255, green: 98 / 255, blue: 159 / 255), location: 0),
                            .init(color: Color(red: 57 / 255, green: 129 / 255, blue: 224 / 255), location: 0.65)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            if let message = viewModel.validationMessage {
                Text(message)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(10)
                    .frame(maxWidth: .infinity)
                    .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding()
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.12), radius: 8)
        .padding(.horizontal, 32)
    }
}
