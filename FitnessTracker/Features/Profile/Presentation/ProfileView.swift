import SwiftUI
import Charts

struct ProfileView: View {
    @State private var viewModel: ProfileViewModel
    private let onLogout: () throws -> Void
    @State private var showLogoutConfirmation = false
    @State private var logoutFailed = false

    @State private var insightRequestID = UUID()

    init(viewModel: ProfileViewModel, onLogout: @escaping () throws -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onLogout = onLogout
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                if viewModel.isLoadingOverview && viewModel.overview == nil {
                    ProgressView("Loading profile…")
                        .frame(maxWidth: .infinity)
                }
                if let error = viewModel.overviewError {
                    VStack(spacing: 8) {
                        Text("Failed to load profile")
                            .font(.headline)
                        Text(error)
                            .foregroundStyle(.secondary)
                        Button("Retry") {
                            Task { await viewModel.loadOverview() }
                        }
                        .disabled(viewModel.isLoadingOverview)
                    }
                    .frame(maxWidth: .infinity)
                }
                VStack(spacing: 24) {
                    HStack {
                        Text("Weekly overview")
                            .font(.system(size: 18, weight: .semibold))
                        Spacer()
                        Text("Last 7 days")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 24) {
                        metricCard(value: viewModel.overview.map { String($0.summary.workoutsCount) } ?? "—", label: "Workouts")
                        metricCard(value: viewModel.overview.map { String($0.summary.setsCount) } ?? "—", label: "Sets")
                        metricCard(value: volumeText, label: "Volume")
                    }
                }

                if let overview = viewModel.overview {
                    StrengthProgressView(viewModel: viewModel, exercises: overview.strengthExercises)
                }
                MuscleBalanceView(
                    muscles: viewModel.overview?.muscleDistribution.items ?? [],
                    isLoading: viewModel.isLoadingOverview || (viewModel.overview == nil && viewModel.overviewError == nil),
                    hasLoadError: viewModel.overview == nil && viewModel.overviewError != nil
                )
                AICoachView(viewModel: viewModel) { insightRequestID = UUID() }
                    .task(id: viewModel.showsCoachInsight ? insightRequestID : nil) {
                        await viewModel.loadCoachInsight()
                    }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .task { await viewModel.loadOverview() }
        .refreshable {
            insightRequestID = UUID()
            await viewModel.loadOverview()
        }
        .background(Color.white)
        .preferredColorScheme(.light)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Profile")
                    .font(.system(size: 22, weight: .semibold))
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) {
                        showLogoutConfirmation = true
                    } label: {
                        Label("Log out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                }
                .accessibilityLabel("Profile options")
            }
        }
        .alert("Log out?", isPresented: $showLogoutConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Log out", role: .destructive) {
                do {
                    try onLogout()
                } catch {
                    logoutFailed = true
                }
            }
        } message: {
            Text("You’ll need to sign in again to access your workouts on this device.")
        }
        .alert("Couldn’t log out", isPresented: $logoutFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please try again.")
        }
    }
    private var volumeText: String {
        guard let volume = viewModel.overview?.summary.volumeKg else { return "—" }
        if volume >= 1000 {
            return (volume / 1000).formatted(.number.precision(.fractionLength(1))) + "t"
        }
        return volume.formatted(.number.precision(.fractionLength(0...1))) + "kg"
    }

    private func metricCard(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 20, weight: .semibold))

            Text(label)
                .font(.system(size: 16))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(.white)
                .shadow(
                    color: .black.opacity(0.10),
                    radius: 8,
                    y: 3
                )
        )
    }
}

private struct StrengthProgressView: View {
    let viewModel: ProfileViewModel
    let exercises: [StrengthExercise]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let plotHeight: CGFloat = 210

    private var showsChart: Bool {
        let status = viewModel.strengthProgress?.status
        return status == .ready || status == .insufficientData
    }

    private var appearanceAnimation: Animation? {
        showsChart && !reduceMotion ? .easeOut(duration: 0.2) : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Strength progress")
                    .font(.system(size: 20, weight: .semibold))
                Spacer()
                let percent = viewModel.strengthProgress?.change?.percent
                Text(((percent ?? 0) / 100).formatted(.percent.precision(.fractionLength(0...1)).sign(strategy: .always(includingZero: false))))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.green.opacity(0.2), in: Capsule())
                    .opacity(percent == nil ? 0 : 1)
                    .accessibilityHidden(percent == nil)
                    .animation(appearanceAnimation, value: percent != nil)
            }

            if let selected = viewModel.selectedStrengthExercise {
                Menu {
                    ForEach(exercises) { exercise in
                        Button(exercise.name) {
                            viewModel.selectStrengthExercise(exercise)
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(selected.name)
                            .lineLimit(1)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .font(.system(size: 14))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6), in: Capsule())
                }
                .buttonStyle(.plain)

                Text("Estimated 1RM")
                    .font(.system(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity)
                    .opacity(showsChart ? 1 : 0)
                    .accessibilityHidden(!showsChart)
                    .animation(appearanceAnimation, value: showsChart)

                ZStack {
                    if let message = viewModel.strengthError {
                        VStack(spacing: 12) {
                            Text(message).foregroundStyle(.secondary)
                            Button("Retry") { viewModel.selectStrengthExercise(selected) }
                        }
                    } else if let progress = viewModel.strengthProgress {
                        switch progress.status {
                        case .ready, .insufficientData:
                            strengthChart(progress.points)
                                .transition(.opacity)
                        case .noData:
                            Text("No 1RM estimates in the last six weeks.")
                        case .unsupported:
                            Text("1RM estimates are unavailable for this exercise.")
                        }
                    } else {
                        ProgressView("Loading strength progress…")
                            .transition(.identity)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: plotHeight)
                .padding(.bottom, 32)
                .animation(appearanceAnimation, value: showsChart)

                let needsMoreData = viewModel.strengthProgress?.status == .insufficientData
                Text("Progress is available after two weeks with estimates.")
                    .font(.footnote).foregroundStyle(.secondary)
                    .opacity(needsMoreData ? 1 : 0)
                    .accessibilityHidden(!needsMoreData)
            } else {
                Text("No exercises with 1RM estimates in the last six weeks.")
                    .foregroundStyle(.secondary)
            }
        }
        .task(id: viewModel.strengthRequestID) { [requestID = viewModel.strengthRequestID] in
            await viewModel.loadStrengthProgress(requestID: requestID)
        }
    }

    private struct ChartWeek: Identifiable {
        let date: Date
        let weight: Double?
        let segment: Int
        var id: Date { date }
    }

    private func strengthChart(_ points: [StrengthProgress.Point]) -> some View {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        var segment = 0
        let records = points.compactMap { point -> ChartWeek? in
            guard let date = formatter.date(from: point.weekStart) else { return nil }
            if point.estimated1RmKg == nil { segment += 1 }
            return ChartWeek(date: date, weight: point.estimated1RmKg, segment: segment)
        }
        let weights = records.compactMap(\.weight)
        let lower = max(0, floor(((weights.min() ?? 0) - 5) / 10) * 10)
        let upper = ceil(((weights.max() ?? 0) + 5) / 10) * 10

        return Group {
            if let firstWeek = records.first?.date, let lastWeek = records.last?.date {
                Chart {
                    ForEach(records) { record in
                        if let weight = record.weight {
                            AreaMark(
                                x: .value("Date", record.date),
                                yStart: .value("Baseline", lower),
                                yEnd: .value("1RM", weight),
                                series: .value("Segment", record.segment)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    stops: [
                                        .init(color: Color.blue.opacity(0.24), location: 0),
                                        .init(color: Color.blue.opacity(0.08), location: 0.65),
                                        .init(color: Color.blue.opacity(0), location: 1)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )

                            LineMark(
                                x: .value("Date", record.date),
                                y: .value("1RM", weight),
                                series: .value("Segment", record.segment)
                            )
                            .foregroundStyle(.blue)
                            .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                            .symbol(Circle())
                            .symbolSize(28)
                        }
                    }
                }
                .chartXScale(domain: firstWeek...lastWeek, range: .plotDimension(padding: 0))
                .chartYScale(domain: lower...upper)
                .chartYAxis {
                    AxisMarks(
                        position: .leading,
                        values: .automatic(desiredCount: 4)
                    ) { _ in
                        AxisValueLabel()
                            .font(.system(size: 12))
                            .foregroundStyle(Color.gray)
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.gray.opacity(0.16))
                    }
                }
                .chartXAxis {
                    AxisMarks(values: records.map(\.date)) {
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.gray.opacity(0.16))
                    }
                }
                .chartPlotStyle { plot in
                    plot
                        .background(.clear)
                        .overlay {
                            GeometryReader { geometry in
                                Path { path in
                                    path.move(to: .zero)
                                    path.addLine(to: CGPoint(x: 0, y: geometry.size.height))
                                    path.addLine(to: CGPoint(x: geometry.size.width, y: geometry.size.height))
                                }
                                .stroke(Color.gray.opacity(0.65), lineWidth: 1)
                            }
                            .allowsHitTesting(false)
                        }
                }
                .chartOverlay { proxy in
                    GeometryReader { geometry in
                        if let plotFrame = proxy.plotFrame {
                            let frame = geometry[plotFrame]

                            ForEach(records) { record in
                                if let x = proxy.position(forX: record.date) {
                                    Text(record.date, format: .dateTime.month(.abbreviated).day())
                                        .font(.system(size: 12))
                                        .foregroundStyle(Color.gray)
                                        .fixedSize()
                                        .position(x: frame.minX + x, y: frame.maxY + 18)
                                }
                            }
                        }
                    }
                    .allowsHitTesting(false)
                }
            }
        }
    }
}

private struct MuscleBalanceView: View {
    let muscles: [MuscleShare]

    let isLoading: Bool
    let hasLoadError: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Muscle Balance")
                .font(.system(size: 20, weight: .semibold))

            if isLoading && muscles.isEmpty {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(0..<4) { _ in
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Muscle group")
                                .font(.system(size: 16))
                                .redacted(reason: .placeholder)
                            LoadingWave()
                        }
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading muscle balance")
            } else if hasLoadError {
                Text("Couldn’t load muscle balance.")
                    .foregroundStyle(.secondary)
            } else {
                if muscles.allSatisfy({ $0.share == 0 }) {
                    Text("No muscle activity in the last 7 days")
                        .foregroundStyle(.secondary)
                }
                ForEach(muscles) { muscle in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(muscle.name)
                            .font(.system(size: 16))
                        if isLoading {
                            LoadingWave()
                        } else {
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color(.systemGray5))
                                    Capsule()
                                        .fill(Color.blue)
                                        .frame(width: geometry.size.width * min(max(muscle.share, 0), 1))
                                }
                            }
                            .frame(height: 7)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(muscle.name)
                    .accessibilityValue(isLoading ? "Loading" : "\(Int(muscle.share * 100)) percent of the most trained muscle group")
                }
            }
        }
        .profileCard()
    }
}

private struct LoadingWave: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Capsule()
            .fill(Color(.systemGray5))
            .overlay {
                if !reduceMotion {
                    GeometryReader { geometry in
                        let width = geometry.size.width
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.9), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: width * 0.5)
                        .keyframeAnimator(initialValue: CGFloat.zero, repeating: true) { band, progress in
                            band.offset(x: width * (1.5 * progress - 0.5))
                        } keyframes: { _ in
                            LinearKeyframe(1, duration: 1.25)
                        }
                    }
                }
            }
            .clipShape(Capsule())
            .frame(height: 7)
            .accessibilityHidden(true)
    }
}

private struct AICoachView: View {
    let viewModel: ProfileViewModel
    let retryInsight: () -> Void

    @State private var question = ""
    @FocusState private var isQuestionFocused: Bool

    private var trimmedQuestion: String {
        question.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundStyle(.blue)
                    .font(.system(size: 24))
                Text("AI Coach")
                    .font(.system(size: 20, weight: .semibold))
            }

            switch viewModel.coachState {
            case .insight(let state):
                insightContent(state)
            case .idle:
                EmptyView()
            case .asking:
                loadingLines(label: "Preparing your answer")
            case .answer(let question, let text):
                VStack(alignment: .leading, spacing: 8) {
                    Text(question).fontWeight(.medium)
                    Text(text)
                }
            case .failure(let message):
                Text(message).foregroundStyle(.red)
            }

            HStack(spacing: 10) {
                TextField("Ask here...", text: $question, axis: .vertical)
                    .lineLimit(1...4)
                    .focused($isQuestionFocused)
                    .disabled(viewModel.isCoachLoading)
                    .accessibilityLabel("Ask AI Coach")

                Button {
                    let message = trimmedQuestion
                    question = ""
                    isQuestionFocused = false
                    Task {
                        await viewModel.askCoach(question: message)
                        if case .failure = viewModel.coachState, question.isEmpty {
                            question = message
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Color.blue, in: Circle())
                        .frame(width: 44, height: 44)
                }
                .disabled(!(1...2000).contains(trimmedQuestion.count) || viewModel.isCoachLoading)
                .accessibilityLabel("Send question")
            }
            .padding(.leading, 16)
            .padding(.trailing, 6)
            .padding(.vertical, 6)
            .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 28))
            if trimmedQuestion.count > 2000 {
                Text("Use 2,000 characters or fewer.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .font(.system(size: 16))
        .profileCard()
    }

    @ViewBuilder
    private func insightContent(_ state: CoachInsightState) -> some View {
        switch state {
        case .loading:
            loadingLines(label: "Preparing your recommendation")
        case .ready(let text):
            Text(text)
        case .insufficientData:
            Text("Log a working set to get a training recommendation.")
                .foregroundStyle(.secondary)
        case .unavailable(let message, let retryAt):
            VStack(alignment: .leading, spacing: 8) {
                Text(message).foregroundStyle(.secondary)
                if let retryAt {
                    TimelineView(.explicit([Date.now, retryAt].sorted())) { context in
                        Button("Retry", action: retryInsight)
                            .disabled(context.date < retryAt)
                    }
                }
            }
        }
    }

    private func loadingLines(label: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            LoadingWave()
            GeometryReader { proxy in
                LoadingWave().frame(width: proxy.size.width * 0.72)
            }
            .frame(height: 7)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

}

private extension View {
    func profileCard() -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.white)
                    .shadow(color: .black.opacity(0.08), radius: 12, y: 3)
            }
    }
}
