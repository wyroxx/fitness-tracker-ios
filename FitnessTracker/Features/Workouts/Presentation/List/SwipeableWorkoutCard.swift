import SwiftUI

struct SwipeableWorkoutCard: View {
    let workout: Workout
    @Binding var revealedWorkoutID: Int?
    let onDelete: () -> Void

    @State private var translation: CGFloat = 0

    private let actionWidth: CGFloat = 80
    private var isOpen: Bool { revealedWorkoutID == workout.id }

    private var revealedWidth: CGFloat {
        let start = isOpen ? actionWidth : 0
        return min(actionWidth, max(0, start - translation))
    }

    var body: some View {
        WorkoutCard(workout: workout)
            .overlay {
                if isOpen {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { revealedWorkoutID = nil }
                }
            }
            .padding(.trailing, revealedWidth)
            .overlay(alignment: .trailing) {
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: actionWidth)
                        .frame(maxHeight: .infinity)
                        .background(.red)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .frame(width: revealedWidth, alignment: .trailing)
                .clipped()
                .allowsHitTesting(isOpen)
                .accessibilityLabel("Delete workout")
                .accessibilityHidden(!isOpen)
            }
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .contentShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 4)
            .padding(.leading, -revealedWidth)
            .animation(.snappy(duration: 0.22), value: isOpen)
            .gesture(HorizontalSwipe { distance in
                translation = distance
            } onEnd: { distance in
                withAnimation(.snappy(duration: 0.22)) {
                    if let distance, abs(distance) >= 24 {
                        revealedWorkoutID = distance < 0 ? workout.id : nil
                    }
                    translation = 0
                }
            })
            .accessibilityElement(children: .contain)
            .accessibilityAction(named: isOpen ? "Hide delete button" : "Show delete button") {
                revealedWorkoutID = isOpen ? nil : workout.id
            }
    }
}

private struct HorizontalSwipe: UIGestureRecognizerRepresentable {
    let onChange: (CGFloat) -> Void
    let onEnd: (CGFloat?) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let recognizer = UIPanGestureRecognizer()
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        let distance = recognizer.translation(in: recognizer.view).x
        switch recognizer.state {
        case .began, .changed: onChange(distance)
        case .ended: onEnd(distance)
        case .cancelled, .failed: onEnd(nil)
        default: break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return false }
            let velocity = pan.velocity(in: pan.view)
            return abs(velocity.x) > abs(velocity.y)
        }
    }
}
