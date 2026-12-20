import SwiftUI

struct WorkoutExerciseCard: View {
    let exercise: WorkoutExercise
    let onRemove: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(exercise.name) ×\(exercise.sets.count)")
                .font(.title2)
                .padding(.trailing, 30)
            Spacer()
                .frame(height: 4)
            ForEach(exercise.sets.indices, id: \.self) { index in
                Text(exercise.sets[index].displayText)
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary)
                
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.12), radius: 8)
        .overlay(alignment: .topTrailing) {
            EditorRemoveButton(action: onRemove)
                .accessibilityLabel("Remove \(exercise.name)")
        }
        .padding(.horizontal, 24)
    }
}
