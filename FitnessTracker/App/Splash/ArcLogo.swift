import SwiftUI

struct ArcLogo: View, Animatable {
    static let aspectRatio: CGFloat = 240 / 122
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let scale = size.width / 240
            context.scaleBy(x: scale, y: scale)
            context.clip(to: Path(CGRect(x: 0, y: 0, width: 240, height: 120)))
            let style = StrokeStyle(lineWidth: 21, lineCap: .butt)

            for stroke in Self.strokes where progress > stroke.start {
                let t = min(1, (progress - stroke.start) / (stroke.end - stroke.start))
                let eased = t * t * (3 - 2 * t)
                context.stroke(stroke.path.trimmedPath(from: 0, to: eased), with: .color(.black), style: style)
            }
        }
    }

    // Each stroke has its own interval on the same timeline. Hold the completed logo at the end.
    private static let strokes: [(start: CGFloat, end: CGFloat, path: Path)] = [
        // Extend the arch below the baseline so both feet end horizontally.
        (0, 0.36, Path { path in
            path.move(to: CGPoint(x: 11, y: 124))
            path.addLine(to: CGPoint(x: 29, y: 43))
            path.addCurve(to: CGPoint(x: 57, y: 12),
                          control1: CGPoint(x: 34, y: 21), control2: CGPoint(x: 43, y: 12))
            path.addCurve(to: CGPoint(x: 85, y: 43),
                          control1: CGPoint(x: 71, y: 12), control2: CGPoint(x: 80, y: 21))
            path.addLine(to: CGPoint(x: 103, y: 124))
        }),
        (0.34, 0.46, Path { path in
            path.move(to: CGPoint(x: 23, y: 70))
            path.addLine(to: CGPoint(x: 91, y: 70))
        }),
        (0.42, 0.56, Path { path in
            path.move(to: CGPoint(x: 134, y: 120))
            path.addLine(to: CGPoint(x: 134, y: 47))
        }),
        (0.53, 0.66, Path { path in
            path.move(to: CGPoint(x: 134, y: 87))
            path.addCurve(to: CGPoint(x: 165, y: 56),
                          control1: CGPoint(x: 134, y: 67), control2: CGPoint(x: 147, y: 56))
            path.addLine(to: CGPoint(x: 169, y: 56))
        }),
        (0.64, 0.87, Path { path in
            path.addArc(center: CGPoint(x: 206, y: 83), radius: 26.5,
                        startAngle: .degrees(-36), endAngle: .degrees(36), clockwise: true)
        })
    ]
}
