import SwiftUI

struct ContentView: View {
    let store: AppStore

    var body: some View {
        NavigationSplitView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Chess Academy")
                    .font(.title2.bold())
                    .padding(.bottom, 8)

                ForEach(StudySection.allCases) { section in
                    Button {
                        store.selectedSection = section
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: icon(for: section))
                                .frame(width: 18)
                            Text(section.rawValue)
                                .font(.headline)
                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            store.selectedSection == section ? Color.accentColor.opacity(0.18) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                    }
                    .buttonStyle(.plain)
                }

                Spacer()
            }
            .padding(16)
            .background(Color.black.opacity(0.03))
            .frame(minWidth: 220)
        } detail: {
            HSplitView {
                sectionView
                    .frame(minWidth: 520)
                BoardWorkspace(store: store)
                    .frame(minWidth: 520)
            }
            .background(
                LinearGradient(
                    colors: [Color(red: 0.95, green: 0.92, blue: 0.85), Color(red: 0.84, green: 0.88, blue: 0.84)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        .navigationSplitViewStyle(.balanced)
    }

    @ViewBuilder
    private var sectionView: some View {
        switch store.selectedSection ?? .overview {
        case .overview:
            OverviewPane(store: store)
        case .movement:
            MovementPane(store: store)
        case .tactics:
            TacticsPane(store: store)
        case .openings:
            OpeningsPane(store: store)
        case .famousGames:
            GamesPane(store: store)
        case .drills:
            DrillsPane(store: store)
        }
    }

    private func icon(for section: StudySection) -> String {
        switch section {
        case .overview: "book.pages"
        case .movement: "figure.walk"
        case .tactics: "bolt.shield"
        case .openings: "square.grid.3x3.topleft.filled"
        case .famousGames: "trophy"
        case .drills: "target"
        }
    }
}

struct OverviewPane: View {
    let store: AppStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Chess Academy")
                    .font(.system(size: 36, weight: .bold, design: .serif))

                Text("A native macOS study app for learning movement, tactics, openings, drills, and classic games on one board.")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                HStack(spacing: 16) {
                    StatCard(title: "Lessons", value: "\(store.lessons.count)", caption: "structured guides")
                    StatCard(title: "Openings", value: "\(store.openings.count)", caption: "playable repertoires")
                    StatCard(title: "Drills", value: "\(store.drills.count)", caption: "interactive puzzles")
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("Study Roadmap")
                        .font(.title2.bold())
                    Text("1. Learn how the pieces move.\n2. Study forcing tactics and opening principles.\n3. Explore an opening's ideas, not just its moves.\n4. Replay famous model games.\n5. Solve drills on the live board.")
                        .font(.body)
                        .textSelection(.enabled)
                }
                .padding(20)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))

                LessonsPane(lessons: store.lessons)
            }
            .padding(28)
        }
    }
}

struct MovementPane: View {
    let store: AppStore

    private var movementLessons: [Lesson] {
        store.lessons.filter { $0.title.contains("Moves") || $0.title.contains("Piece") }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PaneHeader(
                    title: "Piece Movement",
                    subtitle: "Learn exactly how each piece moves, captures, and coordinates with the rest of the board."
                )

                VStack(alignment: .leading, spacing: 10) {
                    Text("Board Practice")
                        .font(.headline)
                    Text("Use the board on the right to test legal moves. Try knights jumping over traffic, bishops on long diagonals, rook files, castling, and pawn promotion paths.")
                        .foregroundStyle(.secondary)
                }
                .padding(18)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))

                LessonsPane(lessons: movementLessons)
            }
            .padding(24)
        }
    }
}

struct TacticsPane: View {
    let store: AppStore

    private var tacticLessons: [Lesson] {
        store.lessons.filter { $0.title.contains("Tactical") || $0.title.contains("Endgame") }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PaneHeader(
                    title: "Tactics",
                    subtitle: "Work through forks, pins, skewers, discovered attacks, and basic conversion technique."
                )

                VStack(alignment: .leading, spacing: 10) {
                    Text("Training Focus")
                        .font(.headline)
                    Text("Scan checks, captures, and threats first. Then move into drills to train pattern recognition on the live board.")
                        .foregroundStyle(.secondary)
                }
                .padding(18)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))

                Button("Open Drill Trainer") {
                    store.selectedSection = .drills
                }
                .buttonStyle(.borderedProminent)

                LessonsPane(lessons: tacticLessons)
            }
            .padding(24)
        }
    }
}

struct LessonsPane: View {
    let lessons: [Lesson]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(lessons) { lesson in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(lesson.title)
                                    .font(.title3.bold())
                                Text("\(lesson.subtitle) • \(lesson.difficulty)")
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }

                        Text(lesson.summary)

                        contentGroup(title: "Key Points", items: lesson.keyPoints)
                        contentGroup(title: "Examples", items: lesson.examples)
                    }
                    .padding(20)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
                }
            }
            .padding(24)
        }
    }

    private func contentGroup(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            ForEach(items, id: \.self) { item in
                Label(item, systemImage: "checkmark.circle.fill")
                    .labelStyle(.titleAndIcon)
                    .foregroundStyle(.primary)
            }
        }
    }
}

struct PaneHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.largeTitle.bold())
            Text(subtitle)
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
    }
}

struct OpeningsPane: View {
    let store: AppStore

    var body: some View {
        @Bindable var store = store
        let selectedOpening = store.openings.first { $0.id == store.selectedOpeningID } ?? store.openings[0]

        VStack(alignment: .leading, spacing: 16) {
            Picker("Opening", selection: $store.selectedOpeningID) {
                ForEach(store.openings) { opening in
                    Text(opening.name).tag(Optional(opening.id))
                }
            }
            .onChange(of: store.selectedOpeningID) { _, newValue in
                if let newValue, let opening = store.openings.first(where: { $0.id == newValue }) {
                    store.loadOpening(opening)
                }
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(selectedOpening.name)
                        .font(.largeTitle.bold())
                    Text(selectedOpening.moves.joined(separator: " "))
                        .font(.title3.monospaced())
                        .textSelection(.enabled)

                    infoCard(title: "Core Ideas", items: selectedOpening.ideas)
                    infoCard(title: "Common Plans", items: selectedOpening.commonPlans)
                    infoCard(title: "Typical Tactics", items: selectedOpening.typicalTactics)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Model Games")
                            .font(.title3.bold())
                        ForEach(selectedOpening.famousGames) { game in
                            Button {
                                store.selectedGameID = game.id
                                store.selectedSection = .famousGames
                                store.loadGame(game)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(game.title).font(.headline)
                                    Text("\(game.players) • \(game.event)")
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(14)
                                .background(Color.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 16))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(24)
            }
        }
        .padding(24)
    }

    private func infoCard(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            ForEach(items, id: \.self) { item in
                Text("• \(item)")
            }
        }
        .padding(18)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
    }
}

struct GamesPane: View {
    let store: AppStore

    var body: some View {
        @Bindable var store = store
        let games = store.allGames
        let selectedGame = games.first { $0.id == store.selectedGameID } ?? games[0]

        VStack(alignment: .leading, spacing: 16) {
            Picker("Game", selection: $store.selectedGameID) {
                ForEach(games) { game in
                    Text(game.title).tag(Optional(game.id))
                }
            }
            .onChange(of: store.selectedGameID) { _, newValue in
                if let newValue, let game = games.first(where: { $0.id == newValue }) {
                    store.loadGame(game)
                }
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(selectedGame.title)
                        .font(.largeTitle.bold())
                    Text("\(selectedGame.players) • \(selectedGame.event)")
                        .foregroundStyle(.secondary)
                    Text("Opening: \(selectedGame.opening)")
                        .font(.headline)
                    Text(selectedGame.summary)
                        .padding(.bottom, 6)

                    ForEach(Array(selectedGame.moves.enumerated()), id: \.element.id) { index, move in
                        VStack(alignment: .leading, spacing: 6) {
                            Text("\(index + 1). \(move.san)")
                                .font(.headline.monospaced())
                            Text(move.note)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(24)
            }
        }
        .padding(24)
    }
}

struct DrillsPane: View {
    let store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Drills")
                .font(.largeTitle.bold())

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(store.drills) { drill in
                        Button {
                            store.selectedDrillID = drill.id
                            store.loadDrill(drill)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(drill.title)
                                        .font(.headline)
                                    Spacer()
                                    Text(drill.theme)
                                        .foregroundStyle(.secondary)
                                }
                                Text(drill.prompt)
                                    .foregroundStyle(.secondary)
                                Text(drill.coaching.joined(separator: " "))
                                    .font(.subheadline)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(24)
    }
}

struct BoardWorkspace: View {
    let store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Interactive Board")
                        .font(.title2.bold())
                    Text(store.boardStatus)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Reset Board") {
                    store.resetBoard()
                }
            }

            if store.boardMode == .study {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(store.studyTitle.isEmpty ? "Study Replay" : store.studyTitle)
                                .font(.headline)
                            Text("Move \(store.studyIndex) of \(store.studyMoves.count)")
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        HStack(spacing: 10) {
                            Button {
                                store.stepStudyBackward()
                            } label: {
                                Label("Back", systemImage: "chevron.left")
                            }
                            .disabled(!store.canStepStudyBackward)

                            Button {
                                store.stepStudyForward()
                            } label: {
                                Label("Next", systemImage: "chevron.right")
                            }
                            .disabled(!store.canStepStudyForward)
                        }
                    }

                    Text(store.studyNote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }

            ChessBoardView(store: store)
                .frame(width: 480, height: 480)

            VStack(alignment: .leading, spacing: 10) {
                Text("Coach")
                    .font(.headline)
                Text(store.drillFeedback)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 10) {
                Text("Move History")
                    .font(.headline)
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        if store.moveHistory.isEmpty {
                            Text("No moves yet. Select a piece, then choose a highlighted destination.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(store.moveHistory) { move in
                                Text(move.description)
                                    .font(.body.monospaced())
                            }
                        }
                    }
                }
                .frame(maxHeight: 180)
            }
            .padding(14)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

            Spacer()
        }
        .padding(24)
    }
}

struct ChessBoardView: View {
    let store: AppStore

    var body: some View {
        VStack(spacing: 0) {
            ForEach((0..<8).reversed(), id: \.self) { rank in
                HStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { file in
                        let square = Square(file: file, rank: rank)
                        Button {
                            store.selectSquare(square)
                        } label: {
                            ZStack {
                                Rectangle()
                                    .fill(squareColor(file: file, rank: rank))
                                if store.highlightedMoves.contains(square) {
                                    Circle()
                                        .fill(Color.accentColor.opacity(0.45))
                                        .frame(width: 22, height: 22)
                                }
                                if store.selectedSquare == square {
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.yellow, lineWidth: 4)
                                        .padding(3)
                                }
                                if let piece = store.position.piece(at: square) {
                                    PieceView(piece: piece)
                                }
                                VStack {
                                    HStack {
                                        if file == 0 {
                                            Text("\(rank + 1)")
                                                .font(.caption2.bold())
                                                .padding(4)
                                                .foregroundStyle(.black.opacity(0.7))
                                        }
                                        Spacer()
                                    }
                                    Spacer()
                                    HStack {
                                        Spacer()
                                        if rank == 0 {
                                            Text(String(Character(UnicodeScalar(97 + file) ?? "a")))
                                                .font(.caption2.bold())
                                                .padding(4)
                                                .foregroundStyle(.black.opacity(0.7))
                                        }
                                    }
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.black.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 8)
    }

    private func squareColor(file: Int, rank: Int) -> Color {
        (file + rank).isMultiple(of: 2)
            ? Color(red: 0.95, green: 0.88, blue: 0.75)
            : Color(red: 0.58, green: 0.42, blue: 0.27)
    }
}

struct PieceView: View {
    let piece: Piece

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: piece.color == .white
                            ? [Color.white, Color(red: 0.87, green: 0.84, blue: 0.78)]
                            : [Color(red: 0.28, green: 0.24, blue: 0.21), Color(red: 0.08, green: 0.08, blue: 0.09)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 48, height: 48)
                .overlay(
                    Circle()
                        .stroke(piece.color == .white ? Color.white.opacity(0.9) : Color.black.opacity(0.7), lineWidth: 1.4)
                )
                .shadow(color: .black.opacity(0.22), radius: 4, x: 0, y: 3)

            Circle()
                .fill(Color.white.opacity(piece.color == .white ? 0.32 : 0.08))
                .frame(width: 28, height: 12)
                .offset(y: -11)
                .blur(radius: 1.4)

            Text(piece.glyph)
                .font(.system(size: 31))
                .foregroundStyle(piece.color == .white ? Color(red: 0.35, green: 0.26, blue: 0.16) : Color(red: 0.93, green: 0.9, blue: 0.84))
                .shadow(color: piece.color == .white ? .clear : Color.black.opacity(0.25), radius: 1, x: 0, y: 1)
        }
        .frame(width: 54, height: 54)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
            Text(title)
                .font(.headline)
            Text(caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
