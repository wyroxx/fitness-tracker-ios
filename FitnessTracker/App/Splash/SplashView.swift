import SwiftUI

struct SplashView: View {
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            ArcLogo(progress: reduceMotion ? 1 : progress)
                .aspectRatio(ArcLogo.aspectRatio, contentMode: .fit)
                .frame(maxWidth: 240)
                .padding(.horizontal, 32)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Arc")
        }
        .onAppear {
            if reduceMotion {
                onFinish()
                return
            }
            withAnimation(.linear(duration: 1.65)) {
                progress = 1
            } completion: {
                onFinish()
            }
        }
    }
}

#Preview {
    SplashView {}
}
