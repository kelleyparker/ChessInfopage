import Foundation
import Observation

@Observable
final class AppStore {
    var selectedSection: StudySection? = .overview
    var selectedOpeningID: OpeningLine.ID?
    var selectedGameID: AnnotatedGame.ID?
    var selectedDrillID: Drill.ID?

    var boardMode: BoardMode = .freePlay
    var position: ChessPosition = .initial
    var selectedSquare: Square?
    var highlightedMoves: [Square] = []
    var moveHistory: [MoveRecord] = []
    var boardStatus = "White to move"
    var drillProgressIndex = 0
    var drillFeedback = "Load a drill to begin."
    var activeDrill: Drill?
    var studyMoves: [AnnotatedMove] = []
    var studyIndex = 0
    var studyTitle = ""
    var studySummary = ""
    var studyNote = "Choose an opening or game to load it on the board."

    let lessons = SampleData.lessons
    let openings = SampleData.openings
    let standaloneGames = SampleData.standaloneGames
    let drills = SampleData.drills

    init() {
        selectedOpeningID = openings.first?.id
        selectedGameID = allGames.first?.id
        selectedDrillID = drills.first?.id
    }

    var allGames: [AnnotatedGame] {
        openings.flatMap(\.famousGames) + standaloneGames
    }

    func resetBoard() {
        boardMode = .freePlay
        position = .initial
        selectedSquare = nil
        highlightedMoves = []
        moveHistory = []
        activeDrill = nil
        studyMoves = []
        studyIndex = 0
        studyTitle = ""
        studySummary = ""
        studyNote = "Choose an opening or game to load it on the board."
        drillProgressIndex = 0
        boardStatus = "White to move"
        drillFeedback = "Load a drill to begin."
    }

    func loadOpening(_ opening: OpeningLine) {
        resetBoard()
        boardMode = .study
        studyTitle = opening.name
        studySummary = opening.ideas.joined(separator: " ")
        studyMoves = opening.moves.map {
            AnnotatedMove(san: $0, note: "\(opening.name): \(opening.ideas.first ?? "Study the central ideas and piece placement.")")
        }
        boardStatus = "Loaded \(opening.name)"
        drillFeedback = "Use the arrows to replay the opening on the board."
        studyNote = "Start stepping through \(opening.name)."
    }

    func loadGame(_ game: AnnotatedGame) {
        resetBoard()
        boardMode = .study
        studyTitle = game.title
        studySummary = game.summary
        studyMoves = game.moves
        boardStatus = "Studying \(game.title)"
        drillFeedback = "Use the arrows to replay the game on the board."
        studyNote = game.summary
    }

    func loadDrill(_ drill: Drill) {
        boardMode = .drill
        position = ChessPosition.fromFEN(drill.fen) ?? .initial
        selectedSquare = nil
        highlightedMoves = []
        moveHistory = []
        activeDrill = drill
        drillProgressIndex = 0
        boardStatus = "Drill: \(drill.title)"
        drillFeedback = drill.prompt
        studyNote = "Solve the drill on the live board."
    }

    func selectSquare(_ square: Square) {
        if let selectedSquare, highlightedMoves.contains(square) {
            attemptMove(from: selectedSquare, to: square)
            return
        }

        guard let piece = position.piece(at: square), piece.color == position.sideToMove else {
            self.selectedSquare = nil
            highlightedMoves = []
            return
        }

        selectedSquare = square
        highlightedMoves = position.legalMoves(from: square)
    }

    func attemptMove(from: Square, to: Square) {
        guard boardMode != .study else {
            boardStatus = "Use the study arrows to replay openings and games."
            return
        }
        let legalMoves = position.legalMoves(from: from)
        guard legalMoves.contains(to) else {
            boardStatus = "Illegal move from \(from.notation) to \(to.notation)"
            return
        }

        let notation = position.simpleNotation(from: from, to: to)
        position.makeMove(from: from, to: to)
        moveHistory.append(
            MoveRecord(
                notation: notation,
                description: "Move \(moveHistory.count + 1): \(notation)"
            )
        )
        selectedSquare = nil
        highlightedMoves = []
        boardStatus = position.sideToMove == .white ? "White to move" : "Black to move"

        if boardMode == .drill {
            advanceDrill(with: to.notation)
        }
    }

    func stepStudyForward() {
        guard boardMode == .study, studyIndex < studyMoves.count else { return }
        let move = studyMoves[studyIndex]
        guard applySANMove(move.san) else {
            boardStatus = "Could not replay \(move.san)"
            studyNote = "This move could not be interpreted."
            return
        }

        studyIndex += 1
        studyNote = move.note
        boardStatus = studyIndex == studyMoves.count
            ? "\(studyTitle) complete"
            : "Move \(studyIndex) of \(studyMoves.count)"
    }

    func stepStudyBackward() {
        guard boardMode == .study, studyIndex > 0 else { return }
        studyIndex -= 1
        rebuildStudyPosition()
    }

    var canStepStudyForward: Bool {
        boardMode == .study && studyIndex < studyMoves.count
    }

    var canStepStudyBackward: Bool {
        boardMode == .study && studyIndex > 0
    }

    private func rebuildStudyPosition() {
        position = .initial
        selectedSquare = nil
        highlightedMoves = []
        moveHistory = []

        for idx in 0..<studyIndex {
            _ = applySANMove(studyMoves[idx].san, recordHistory: true)
        }

        if studyIndex == 0 {
            boardStatus = "Start of \(studyTitle)"
            studyNote = studySummary.isEmpty ? "Use the arrows to step through the line." : studySummary
        } else {
            let current = studyMoves[studyIndex - 1]
            boardStatus = "Move \(studyIndex) of \(studyMoves.count)"
            studyNote = current.note
        }
    }

    @discardableResult
    private func applySANMove(_ rawSAN: String, recordHistory: Bool = true) -> Bool {
        let san = normalizeSAN(rawSAN)
        if san == "O-O" || san == "0-0" {
            let from = position.sideToMove == .white ? Square(file: 4, rank: 0) : Square(file: 4, rank: 7)
            let to = position.sideToMove == .white ? Square(file: 6, rank: 0) : Square(file: 6, rank: 7)
            return applyStudyMove(from: from, to: to, san: rawSAN, recordHistory: recordHistory)
        }
        if san == "O-O-O" || san == "0-0-0" {
            let from = position.sideToMove == .white ? Square(file: 4, rank: 0) : Square(file: 4, rank: 7)
            let to = position.sideToMove == .white ? Square(file: 2, rank: 0) : Square(file: 2, rank: 7)
            return applyStudyMove(from: from, to: to, san: rawSAN, recordHistory: recordHistory)
        }

        guard san.count >= 2, let destination = Square(notation: String(san.suffix(2))) else {
            return false
        }

        let pieceType = pieceTypeForSAN(san)
        let hint = sourceHint(for: san, pieceType: pieceType)

        let candidates = position.board.compactMap { square, piece -> Square? in
            guard piece.color == position.sideToMove, piece.type == pieceType else { return nil }
            guard position.legalMoves(from: square).contains(destination) else { return nil }
            if let hint {
                if let file = hint.file, square.file != file { return nil }
                if let rank = hint.rank, square.rank != rank { return nil }
            }
            return square
        }

        guard let from = candidates.first else { return false }
        return applyStudyMove(from: from, to: destination, san: rawSAN, recordHistory: recordHistory)
    }

    @discardableResult
    private func applyStudyMove(from: Square, to: Square, san: String, recordHistory: Bool) -> Bool {
        guard position.legalMoves(from: from).contains(to) else { return false }
        position.makeMove(from: from, to: to)
        selectedSquare = nil
        highlightedMoves = []
        if recordHistory {
            moveHistory.append(
                MoveRecord(
                    notation: san,
                    description: "Move \(moveHistory.count + 1): \(san)"
                )
            )
        }
        return true
    }

    private func normalizeSAN(_ raw: String) -> String {
        var san = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        san = san.replacingOccurrences(of: #"^\d+\.(\.\.)?"#, with: "", options: .regularExpression)
        san = san.replacingOccurrences(of: #"[+#?!]+"#, with: "", options: .regularExpression)
        san = san.replacingOccurrences(of: "=", with: "")
        return san
    }

    private func pieceTypeForSAN(_ san: String) -> PieceType {
        guard let first = san.first else { return .pawn }
        switch first {
        case "K": return .king
        case "Q": return .queen
        case "R": return .rook
        case "B": return .bishop
        case "N": return .knight
        default: return .pawn
        }
    }

    private func sourceHint(for san: String, pieceType: PieceType) -> (file: Int?, rank: Int?)? {
        let destinationRemoved = String(san.dropLast(2))
        let base = pieceType == .pawn ? destinationRemoved : String(destinationRemoved.dropFirst())
        let cleaned = base.replacingOccurrences(of: "x", with: "")
        guard !cleaned.isEmpty else { return nil }

        var fileHint: Int?
        var rankHint: Int?
        for char in cleaned {
            if let ascii = char.asciiValue, ascii >= 97, ascii <= 104 {
                fileHint = Int(ascii - 97)
            } else if let value = char.wholeNumberValue, (1...8).contains(value) {
                rankHint = value - 1
            }
        }
        return (fileHint, rankHint)
    }

    private func advanceDrill(with playedSquare: String) {
        guard let activeDrill else { return }
        guard drillProgressIndex < activeDrill.solutionSquares.count else { return }

        let expectedSquare = activeDrill.solutionSquares[drillProgressIndex]
        if playedSquare == expectedSquare {
            drillProgressIndex += 1
            if drillProgressIndex == activeDrill.solutionSquares.count {
                drillFeedback = "Solved. \(activeDrill.coaching.joined(separator: " "))"
                boardStatus = "Drill complete"
            } else {
                drillFeedback = "Good. Next key square: \(activeDrill.solutionSquares[drillProgressIndex])"
            }
        } else {
            drillFeedback = "That move misses the idea. Focus on the target square \(expectedSquare)."
        }
    }
}
