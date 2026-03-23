import Foundation

enum PieceColor: String, Codable {
    case white
    case black

    var opposite: PieceColor { self == .white ? .black : .white }
    var pawnDirection: Int { self == .white ? 1 : -1 }
    var homeRank: Int { self == .white ? 1 : 6 }
    var promotionRank: Int { self == .white ? 7 : 0 }
}

enum PieceType: String, Codable {
    case king
    case queen
    case rook
    case bishop
    case knight
    case pawn

    var symbol: String {
        switch self {
        case .king: "K"
        case .queen: "Q"
        case .rook: "R"
        case .bishop: "B"
        case .knight: "N"
        case .pawn: "P"
        }
    }

    var glyph: String {
        switch self {
        case .king: "♔"
        case .queen: "♕"
        case .rook: "♖"
        case .bishop: "♗"
        case .knight: "♘"
        case .pawn: "♙"
        }
    }
}

struct Piece: Codable, Hashable {
    let color: PieceColor
    let type: PieceType

    var glyph: String {
        switch (color, type) {
        case (.white, .king): "♔"
        case (.white, .queen): "♕"
        case (.white, .rook): "♖"
        case (.white, .bishop): "♗"
        case (.white, .knight): "♘"
        case (.white, .pawn): "♙"
        case (.black, .king): "♚"
        case (.black, .queen): "♛"
        case (.black, .rook): "♜"
        case (.black, .bishop): "♝"
        case (.black, .knight): "♞"
        case (.black, .pawn): "♟"
        }
    }
}

struct Square: Hashable, Codable, Identifiable {
    let file: Int
    let rank: Int

    var id: String { notation }

    var notation: String {
        let fileLetter = Character(UnicodeScalar(97 + file) ?? "a")
        return "\(fileLetter)\(rank + 1)"
    }

    init(file: Int, rank: Int) {
        self.file = file
        self.rank = rank
    }

    init?(notation: String) {
        guard notation.count == 2,
              let fileChar = notation.lowercased().first,
              let fileScalar = fileChar.asciiValue,
              let rankChar = notation.last,
              let rank = Int(String(rankChar)) else {
            return nil
        }

        let file = Int(fileScalar) - 97
        let zeroIndexedRank = rank - 1
        guard (0..<8).contains(file), (0..<8).contains(zeroIndexedRank) else {
            return nil
        }

        self.file = file
        self.rank = zeroIndexedRank
    }
}

struct MoveRecord: Identifiable, Hashable {
    let id = UUID()
    let notation: String
    let description: String
}

struct CastlingRights: Codable, Hashable {
    var whiteKingSide = true
    var whiteQueenSide = true
    var blackKingSide = true
    var blackQueenSide = true
}

struct ChessPosition: Hashable {
    var board: [Square: Piece]
    var sideToMove: PieceColor
    var castlingRights: CastlingRights
    var enPassantTarget: Square?
    var halfMoveClock: Int
    var fullMoveNumber: Int

    static let initial = ChessPosition(
        board: Self.makeInitialBoard(),
        sideToMove: .white,
        castlingRights: CastlingRights(),
        enPassantTarget: nil,
        halfMoveClock: 0,
        fullMoveNumber: 1
    )

    static func makeInitialBoard() -> [Square: Piece] {
        var board: [Square: Piece] = [:]
        let backRank: [PieceType] = [.rook, .knight, .bishop, .queen, .king, .bishop, .knight, .rook]

        for file in 0..<8 {
            board[Square(file: file, rank: 1)] = Piece(color: .white, type: .pawn)
            board[Square(file: file, rank: 6)] = Piece(color: .black, type: .pawn)
            board[Square(file: file, rank: 0)] = Piece(color: .white, type: backRank[file])
            board[Square(file: file, rank: 7)] = Piece(color: .black, type: backRank[file])
        }

        return board
    }

    static func fromFEN(_ fen: String) -> ChessPosition? {
        let fields = fen.split(separator: " ")
        guard fields.count >= 4 else { return nil }

        let rows = fields[0].split(separator: "/")
        guard rows.count == 8 else { return nil }

        var board: [Square: Piece] = [:]
        for (fenRankIndex, row) in rows.enumerated() {
            var file = 0
            let rank = 7 - fenRankIndex
            for char in row {
                if let digit = char.wholeNumberValue {
                    file += digit
                    continue
                }

                let color: PieceColor = char.isUppercase ? .white : .black
                let lowered = Character(char.lowercased())
                let type: PieceType
                switch lowered {
                case "k": type = .king
                case "q": type = .queen
                case "r": type = .rook
                case "b": type = .bishop
                case "n": type = .knight
                case "p": type = .pawn
                default: return nil
                }

                guard file < 8 else { return nil }
                board[Square(file: file, rank: rank)] = Piece(color: color, type: type)
                file += 1
            }
            guard file == 8 else { return nil }
        }

        let sideToMove: PieceColor = fields[1] == "w" ? .white : .black
        var castling = CastlingRights(
            whiteKingSide: false,
            whiteQueenSide: false,
            blackKingSide: false,
            blackQueenSide: false
        )
        let castlingField = fields[2]
        if castlingField.contains("K") { castling.whiteKingSide = true }
        if castlingField.contains("Q") { castling.whiteQueenSide = true }
        if castlingField.contains("k") { castling.blackKingSide = true }
        if castlingField.contains("q") { castling.blackQueenSide = true }

        let enPassant = fields[3] == "-" ? nil : Square(notation: String(fields[3]))
        let halfMoveClock = fields.count > 4 ? Int(fields[4]) ?? 0 : 0
        let fullMoveNumber = fields.count > 5 ? Int(fields[5]) ?? 1 : 1

        return ChessPosition(
            board: board,
            sideToMove: sideToMove,
            castlingRights: castling,
            enPassantTarget: enPassant,
            halfMoveClock: halfMoveClock,
            fullMoveNumber: fullMoveNumber
        )
    }

    func piece(at square: Square) -> Piece? {
        board[square]
    }

    func isInside(_ file: Int, _ rank: Int) -> Bool {
        (0..<8).contains(file) && (0..<8).contains(rank)
    }

    func legalMoves(from square: Square) -> [Square] {
        guard let piece = piece(at: square), piece.color == sideToMove else { return [] }

        return pseudoLegalMoves(from: square).filter { destination in
            var copy = self
            copy.makeMove(from: square, to: destination)
            return !copy.isKingInCheck(color: piece.color)
        }
    }

    func pseudoLegalMoves(from square: Square) -> [Square] {
        guard let piece = piece(at: square) else { return [] }

        switch piece.type {
        case .pawn:
            return pawnMoves(from: square, color: piece.color)
        case .knight:
            return knightMoves(from: square, color: piece.color)
        case .bishop:
            return slidingMoves(from: square, color: piece.color, directions: [(1, 1), (1, -1), (-1, 1), (-1, -1)])
        case .rook:
            return slidingMoves(from: square, color: piece.color, directions: [(1, 0), (-1, 0), (0, 1), (0, -1)])
        case .queen:
            return slidingMoves(from: square, color: piece.color, directions: [(1, 1), (1, -1), (-1, 1), (-1, -1), (1, 0), (-1, 0), (0, 1), (0, -1)])
        case .king:
            return kingMoves(from: square, color: piece.color)
        }
    }

    func isKingInCheck(color: PieceColor) -> Bool {
        guard let kingSquare = board.first(where: { $0.value.color == color && $0.value.type == .king })?.key else {
            return false
        }
        return isSquareAttacked(kingSquare, by: color.opposite)
    }

    func isSquareAttacked(_ square: Square, by attacker: PieceColor) -> Bool {
        for (origin, piece) in board where piece.color == attacker {
            switch piece.type {
            case .pawn:
                let offsets = [(1, attacker.pawnDirection), (-1, attacker.pawnDirection)]
                for (df, dr) in offsets {
                    if square.file == origin.file + df && square.rank == origin.rank + dr {
                        return true
                    }
                }
            case .knight:
                let deltas = [(1, 2), (2, 1), (-1, 2), (-2, 1), (1, -2), (2, -1), (-1, -2), (-2, -1)]
                if deltas.contains(where: { square.file == origin.file + $0.0 && square.rank == origin.rank + $0.1 }) {
                    return true
                }
            case .bishop:
                if attacksAlongRay(from: origin, to: square, directions: [(1, 1), (1, -1), (-1, 1), (-1, -1)]) {
                    return true
                }
            case .rook:
                if attacksAlongRay(from: origin, to: square, directions: [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
                    return true
                }
            case .queen:
                if attacksAlongRay(from: origin, to: square, directions: [(1, 1), (1, -1), (-1, 1), (-1, -1), (1, 0), (-1, 0), (0, 1), (0, -1)]) {
                    return true
                }
            case .king:
                if max(abs(square.file - origin.file), abs(square.rank - origin.rank)) == 1 {
                    return true
                }
            }
        }
        return false
    }

    private func attacksAlongRay(from origin: Square, to target: Square, directions: [(Int, Int)]) -> Bool {
        for (df, dr) in directions {
            var file = origin.file + df
            var rank = origin.rank + dr
            while isInside(file, rank) {
                let current = Square(file: file, rank: rank)
                if current == target {
                    return true
                }
                if board[current] != nil {
                    break
                }
                file += df
                rank += dr
            }
        }
        return false
    }

    private func pawnMoves(from square: Square, color: PieceColor) -> [Square] {
        var moves: [Square] = []
        let forwardOne = Square(file: square.file, rank: square.rank + color.pawnDirection)
        if isInside(forwardOne.file, forwardOne.rank), board[forwardOne] == nil {
            moves.append(forwardOne)
            let forwardTwo = Square(file: square.file, rank: square.rank + color.pawnDirection * 2)
            if square.rank == color.homeRank, board[forwardTwo] == nil {
                moves.append(forwardTwo)
            }
        }

        for fileOffset in [-1, 1] {
            let target = Square(file: square.file + fileOffset, rank: square.rank + color.pawnDirection)
            guard isInside(target.file, target.rank) else { continue }
            if let occupant = board[target], occupant.color != color {
                moves.append(target)
            } else if enPassantTarget == target {
                moves.append(target)
            }
        }

        return moves
    }

    private func knightMoves(from square: Square, color: PieceColor) -> [Square] {
        let deltas = [(1, 2), (2, 1), (-1, 2), (-2, 1), (1, -2), (2, -1), (-1, -2), (-2, -1)]
        return deltas.compactMap { df, dr in
            let target = Square(file: square.file + df, rank: square.rank + dr)
            guard isInside(target.file, target.rank) else { return nil }
            if let occupant = board[target], occupant.color == color { return nil }
            return target
        }
    }

    private func slidingMoves(from square: Square, color: PieceColor, directions: [(Int, Int)]) -> [Square] {
        var results: [Square] = []
        for (df, dr) in directions {
            var file = square.file + df
            var rank = square.rank + dr
            while isInside(file, rank) {
                let target = Square(file: file, rank: rank)
                if let occupant = board[target] {
                    if occupant.color != color {
                        results.append(target)
                    }
                    break
                }
                results.append(target)
                file += df
                rank += dr
            }
        }
        return results
    }

    private func kingMoves(from square: Square, color: PieceColor) -> [Square] {
        var moves: [Square] = []
        for df in -1...1 {
            for dr in -1...1 where !(df == 0 && dr == 0) {
                let target = Square(file: square.file + df, rank: square.rank + dr)
                guard isInside(target.file, target.rank) else { continue }
                if let occupant = board[target], occupant.color == color { continue }
                moves.append(target)
            }
        }

        let rights = castlingRights
        if color == .white, square == Square(file: 4, rank: 0), !isKingInCheck(color: .white) {
            if rights.whiteKingSide,
               board[Square(file: 5, rank: 0)] == nil,
               board[Square(file: 6, rank: 0)] == nil,
               !isSquareAttacked(Square(file: 5, rank: 0), by: .black),
               !isSquareAttacked(Square(file: 6, rank: 0), by: .black) {
                moves.append(Square(file: 6, rank: 0))
            }
            if rights.whiteQueenSide,
               board[Square(file: 3, rank: 0)] == nil,
               board[Square(file: 2, rank: 0)] == nil,
               board[Square(file: 1, rank: 0)] == nil,
               !isSquareAttacked(Square(file: 3, rank: 0), by: .black),
               !isSquareAttacked(Square(file: 2, rank: 0), by: .black) {
                moves.append(Square(file: 2, rank: 0))
            }
        } else if color == .black, square == Square(file: 4, rank: 7), !isKingInCheck(color: .black) {
            if rights.blackKingSide,
               board[Square(file: 5, rank: 7)] == nil,
               board[Square(file: 6, rank: 7)] == nil,
               !isSquareAttacked(Square(file: 5, rank: 7), by: .white),
               !isSquareAttacked(Square(file: 6, rank: 7), by: .white) {
                moves.append(Square(file: 6, rank: 7))
            }
            if rights.blackQueenSide,
               board[Square(file: 3, rank: 7)] == nil,
               board[Square(file: 2, rank: 7)] == nil,
               board[Square(file: 1, rank: 7)] == nil,
               !isSquareAttacked(Square(file: 3, rank: 7), by: .white),
               !isSquareAttacked(Square(file: 2, rank: 7), by: .white) {
                moves.append(Square(file: 2, rank: 7))
            }
        }

        return moves
    }

    mutating func makeMove(from: Square, to: Square) {
        guard var piece = board[from] else { return }
        let isCapture = board[to] != nil
        let isPawnMove = piece.type == .pawn

        if piece.type == .pawn, enPassantTarget == to, board[to] == nil {
            let capturedPawnSquare = Square(file: to.file, rank: from.rank)
            board[capturedPawnSquare] = nil
        }

        board[from] = nil

        if piece.type == .king {
            if piece.color == .white {
                castlingRights.whiteKingSide = false
                castlingRights.whiteQueenSide = false
            } else {
                castlingRights.blackKingSide = false
                castlingRights.blackQueenSide = false
            }

            if abs(to.file - from.file) == 2 {
                if to.file == 6 {
                    let rookFrom = Square(file: 7, rank: from.rank)
                    let rookTo = Square(file: 5, rank: from.rank)
                    board[rookTo] = board[rookFrom]
                    board[rookFrom] = nil
                } else if to.file == 2 {
                    let rookFrom = Square(file: 0, rank: from.rank)
                    let rookTo = Square(file: 3, rank: from.rank)
                    board[rookTo] = board[rookFrom]
                    board[rookFrom] = nil
                }
            }
        }

        if piece.type == .rook {
            if from == Square(file: 0, rank: 0) { castlingRights.whiteQueenSide = false }
            if from == Square(file: 7, rank: 0) { castlingRights.whiteKingSide = false }
            if from == Square(file: 0, rank: 7) { castlingRights.blackQueenSide = false }
            if from == Square(file: 7, rank: 7) { castlingRights.blackKingSide = false }
        }

        if to == Square(file: 0, rank: 0) { castlingRights.whiteQueenSide = false }
        if to == Square(file: 7, rank: 0) { castlingRights.whiteKingSide = false }
        if to == Square(file: 0, rank: 7) { castlingRights.blackQueenSide = false }
        if to == Square(file: 7, rank: 7) { castlingRights.blackKingSide = false }

        if piece.type == .pawn, to.rank == piece.color.promotionRank {
            piece = Piece(color: piece.color, type: .queen)
        }

        board[to] = piece

        if piece.type == .pawn, abs(to.rank - from.rank) == 2 {
            enPassantTarget = Square(file: from.file, rank: (from.rank + to.rank) / 2)
        } else {
            enPassantTarget = nil
        }

        halfMoveClock = (isPawnMove || isCapture) ? 0 : halfMoveClock + 1
        if sideToMove == .black {
            fullMoveNumber += 1
        }
        sideToMove = sideToMove.opposite
    }

    func simpleNotation(from: Square, to: Square) -> String {
        guard let piece = board[from] else { return "\(from.notation)-\(to.notation)" }
        let piecePrefix = piece.type == .pawn ? "" : piece.type.symbol
        let separator = board[to] != nil || (piece.type == .pawn && enPassantTarget == to) ? "x" : "-"
        return "\(piecePrefix)\(from.notation)\(separator)\(to.notation)"
    }
}
