import Foundation

enum StudySection: String, CaseIterable, Identifiable {
    case overview = "Overview"
    case movement = "Piece Movement"
    case tactics = "Tactics"
    case openings = "Openings"
    case famousGames = "Popular Games"
    case drills = "Drills"

    var id: String { rawValue }
}

struct Lesson: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let difficulty: String
    let summary: String
    let keyPoints: [String]
    let examples: [String]
}

struct OpeningLine: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let moves: [String]
    let ideas: [String]
    let commonPlans: [String]
    let typicalTactics: [String]
    let famousGames: [AnnotatedGame]
}

struct AnnotatedGame: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let players: String
    let event: String
    let opening: String
    let summary: String
    let moves: [AnnotatedMove]
}

struct AnnotatedMove: Identifiable, Hashable {
    let id = UUID()
    let san: String
    let note: String
}

struct Drill: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let theme: String
    let prompt: String
    let fen: String
    let solutionSquares: [String]
    let coaching: [String]
}

enum BoardMode: String, CaseIterable, Identifiable {
    case freePlay = "Free Play"
    case study = "Study"
    case drill = "Drill"

    var id: String { rawValue }
}
