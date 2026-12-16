import SwiftUI
import Charts

struct ProfileView: View {
    @State private var viewModel: ProfileViewModel

    init(viewModel: ProfileViewModel) {
        _viewModel = State(initialValue: viewModel)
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

                StrengthProgressView()
                if let overview = viewModel.overview {
                    MuscleBalanceView(muscles: overview.muscleDistribution.items)
                }
                AICoachView(viewModel: viewModel)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .task { await viewModel.loadOverview() }
        .refreshable { await viewModel.loadOverview() }
        .background(Color.white)
        .preferredColorScheme(.light)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Profile")
                    .font(.system(size: 22, weight: .semibold))
            }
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

struct StrengthRecord: Identifiable {
    let id = UUID()
    let date: Date
    let weight: Double
}

struct StrengthProgressView: View {
    @State private var selectedExercise = "Bench Press"

    let exercises = [
        "Bench Press",
        "Squat",
        "Deadlift"
    ]

    let records: [StrengthRecord] = [
        .init(date: .now.addingTimeInterval(-35 * 86400), weight: 80),
        .init(date: .now.addingTimeInterval(-28 * 86400), weight: 84),
        .init(date: .now.addingTimeInterval(-21 * 86400), weight: 86),
        .init(date: .now.addingTimeInterval(-14 * 86400), weight: 84),
        .init(date: .now.addingTimeInterval(-7 * 86400), weight: 86),
        .init(date: .now, weight: 90)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Strength progress")
                    .font(.system(size: 20, weight: .semibold))

                Spacer()

                Text("+8.3%")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Color.green.opacity(0.2),
                        in: Capsule()
                    )
            }
            Menu {
                ForEach(exercises, id: \.self) { exercise in
                    Button(exercise) {
                        selectedExercise = exercise
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(selectedExercise)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                }
                .font(.system(size: 14))
                .foregroundStyle(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.systemGray5), in: Capsule())
            }

            Text("Estimated 1RM")
                .font(.system(size: 14, weight: .medium))
                .frame(maxWidth: .infinity)

            Chart {
                ForEach(records) { record in

                    AreaMark(
                        x: .value("Date", record.date),
                        yStart: .value("Baseline", 70),
                        yEnd: .value("1RM", record.weight)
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
                        y: .value("1RM", record.weight)
                    )
                    .foregroundStyle(.blue)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    .symbol(Circle())
                    .symbolSize(28)
                }
            }
            .chartXScale(range: .plotDimension(padding: 0))
            .chartYScale(domain: 70...100)
            .chartYAxis {
                AxisMarks(
                    position: .leading,
                    values: [70, 80, 90, 100]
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
            .frame(height: 210)
            .padding(.bottom, 32)
        }
    }
}


private struct MuscleBalanceView: View {
    let muscles: [MuscleShare]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Muscle Balance")
                .font(.system(size: 20, weight: .semibold))

            if muscles.isEmpty || muscles.allSatisfy({ $0.share == 0 }) {
                Text("No muscle activity in the last 7 days")
                    .foregroundStyle(.secondary)
            }
            ForEach(muscles) { muscle in
                VStack(alignment: .leading, spacing: 6) {
                    Text(muscle.name)
                        .font(.system(size: 16))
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
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(muscle.name)
                .accessibilityValue("\(Int(muscle.share * 100)) percent of the most trained muscle group")
            }
        }
        .profileCard()
    }
}

private struct AICoachView: View {
    let viewModel: ProfileViewModel

    @State private var question = ""
    @State private var submittedQuestion: String?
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

            VStack(alignment: .leading, spacing: 8) {
                switch viewModel.coachMessageState {
                case .idle:
                    EmptyView()
                case .loading:
                    ProgressView("Asking your coach…")
                case .success(let answer):
                    if let submittedQuestion {
                        Text(submittedQuestion)
                            .fontWeight(.medium)
                    }
                    Text(answer)
                case .failure(let message):
                    Text(message)
                        .foregroundStyle(.red)
                }
            }

            HStack(spacing: 10) {
                TextField("Ask here...", text: $question, axis: .vertical)
                    .lineLimit(1...4)
                    .focused($isQuestionFocused)
                    .disabled(viewModel.isCoachLoading)
                    .accessibilityLabel("Ask AI Coach")

                Button {
                    let message = trimmedQuestion
                    isQuestionFocused = false
                    Task {
                        await viewModel.askCoach(question: message)
                        if case .success = viewModel.coachMessageState {
                            submittedQuestion = message
                            question = ""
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
