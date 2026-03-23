import Foundation

enum SampleData {
    static let lessons: [Lesson] = [
        Lesson(
            title: "How Every Piece Moves",
            subtitle: "The foundation layer of chess",
            difficulty: "Beginner",
            summary: "Learn the movement rules, capture patterns, and practical purpose of each piece so your calculation starts with legal options.",
            keyPoints: [
                "Pawns move forward, capture diagonally, and can promote on the last rank.",
                "Knights jump over pieces and attack in an L-shape.",
                "Bishops control diagonals, rooks own files and ranks, queens combine both.",
                "Kings move one square, but castling improves king safety and rook activity."
            ],
            examples: [
                "Use a knight to fork king and rook because it ignores traffic.",
                "Centralize bishops when pawn chains open diagonals."
            ]
        ),
        Lesson(
            title: "Tactical Themes That Win Material",
            subtitle: "Spot forcing ideas before your opponent does",
            difficulty: "Intermediate",
            summary: "Tactics come from geometry and loose pieces. This lesson organizes the patterns that show up most often in real games.",
            keyPoints: [
                "Pins freeze defenders because moving loses a more valuable target.",
                "Forks attack multiple targets at once, especially with knights and queens.",
                "Skewers reverse the pin: the valuable piece moves, revealing a second target.",
                "Discovered attacks and double checks often create decisive tempo."
            ],
            examples: [
                "A bishop on b5 pins the knight on c6 to the king on e8.",
                "A knight on e6 can fork king, queen, and rook in many structures."
            ]
        ),
        Lesson(
            title: "Opening Principles That Actually Matter",
            subtitle: "Development before memorization",
            difficulty: "Beginner",
            summary: "Rather than memorizing endless theory, use a repeatable checklist: fight for the center, develop pieces, castle, and connect rooks.",
            keyPoints: [
                "Move each minor piece once unless tactics justify a second move.",
                "Do not bring the queen out early into positions where it can be chased.",
                "Castle toward safety, then place rooks on open or semi-open files.",
                "Know the pawn breaks that define your chosen opening."
            ],
            examples: [
                "In the Italian Game, c3 and d4 challenge the center.",
                "In the Sicilian, Black often aims for ...d5 or queenside counterplay."
            ]
        ),
        Lesson(
            title: "Basic Endgame Technique",
            subtitle: "Convert edges without drama",
            difficulty: "Intermediate",
            summary: "Many players reach winning endgames and let them slip. This lesson focuses on king activity, opposition, and rook placement.",
            keyPoints: [
                "Activate your king as soon as the board opens.",
                "In king and pawn endings, opposition decides entry squares.",
                "Rooks belong behind passed pawns, both yours and your opponent's.",
                "Trade into a winning pawn ending only after calculating the race."
            ],
            examples: [
                "Use triangulation to lose a tempo and force zugzwang.",
                "Check from the side when defending rook endings."
            ]
        )
    ]

    static let featuredOpenings: [OpeningLine] = [
        OpeningLine(
            name: "Italian Game",
            moves: ["1.e4", "e5", "2.Nf3", "Nc6", "3.Bc4", "Bc5"],
            ideas: [
                "Rapid development and quick king safety.",
                "Pressure on the f7 square and central control with c3 and d4."
            ],
            commonPlans: [
                "White builds with c3, d4, and Re1 before central expansion.",
                "Black challenges the center and watches for tactical shots on f2 and b2."
            ],
            typicalTactics: [
                "Bxf7+ sacrifices to drag the king into the center.",
                "Ng5 ideas against f7 when Black is careless."
            ],
            famousGames: [
                AnnotatedGame(
                    title: "Evergreen Attack",
                    players: "Adolf Anderssen vs. Jean Dufresne",
                    event: "Berlin, 1852",
                    opening: "Italian Game",
                    summary: "A classic model attacking game where development, open lines, and sacrifices crash through the king.",
                    moves: [
                        AnnotatedMove(san: "1.e4", note: "White claims the center immediately."),
                        AnnotatedMove(san: "1...e5", note: "Black mirrors and keeps symmetry."),
                        AnnotatedMove(san: "2.Nf3", note: "Development with pressure on e5."),
                        AnnotatedMove(san: "2...Nc6", note: "Defends e5 and develops."),
                        AnnotatedMove(san: "3.Bc4", note: "The Italian bishop eyes f7."),
                        AnnotatedMove(san: "3...Bc5", note: "Black copies the setup."),
                        AnnotatedMove(san: "4.b4", note: "The Evans Gambit invites sharp play and open lines."),
                        AnnotatedMove(san: "4...Bxb4", note: "Black accepts the pawn."),
                        AnnotatedMove(san: "5.c3", note: "Tempo on the bishop and preparation for d4."),
                        AnnotatedMove(san: "6.d4", note: "The central break justifies the gambit.")
                    ]
                )
            ]
        ),
        OpeningLine(
            name: "Sicilian Defense",
            moves: ["1.e4", "c5"],
            ideas: [
                "Black fights for imbalance instead of symmetry.",
                "The c-pawn exchange often gives Black active piece play and queenside space."
            ],
            commonPlans: [
                "White often castles kingside and attacks with f4, Be3, Qd2, and g4 in open Sicilians.",
                "Black looks for ...d5 breaks, pressure on c-files, and counterplay against the white king."
            ],
            typicalTactics: [
                "Exchange sacrifice on c3 to shatter White's center.",
                "Knight hops to e5 or c4 to hit weak dark squares."
            ],
            famousGames: [
                AnnotatedGame(
                    title: "Kasparov's Najdorf Attack",
                    players: "Garry Kasparov vs. Veselin Topalov",
                    event: "Wijk aan Zee, 1999",
                    opening: "Sicilian Defense",
                    summary: "One of the most celebrated attacking games ever played, showing the Sicilian's tactical richness.",
                    moves: [
                        AnnotatedMove(san: "1.e4", note: "White enters king-pawn territory."),
                        AnnotatedMove(san: "1...c5", note: "Black chooses asymmetry and counterplay."),
                        AnnotatedMove(san: "2.Nf3", note: "Natural development and preparation for d4."),
                        AnnotatedMove(san: "2...d6", note: "Supporting ...Nf6 and ...e5 or ...d5 ideas."),
                        AnnotatedMove(san: "3.d4", note: "Opening the center and challenging Black's structure."),
                        AnnotatedMove(san: "3...cxd4", note: "Black accepts the open Sicilian battle."),
                        AnnotatedMove(san: "4.Nxd4", note: "White recaptures with activity."),
                        AnnotatedMove(san: "5.Nc3", note: "The mainline structure is on the board.")
                    ]
                )
            ]
        ),
        OpeningLine(
            name: "Queen's Gambit",
            moves: ["1.d4", "d5", "2.c4"],
            ideas: [
                "White offers a flank pawn to undermine Black's center.",
                "The opening leads to strategic battles over space, minority attack themes, and isolated pawn structures."
            ],
            commonPlans: [
                "White develops smoothly, often with Nc3, Nf3, Bg5, and e3.",
                "Black chooses between holding the center, returning the pawn, or counterstriking with ...c5."
            ],
            typicalTactics: [
                "Pins on the c-file and pressure against isolated queens pawns.",
                "Minority attack on the queenside to create weak pawns."
            ],
            famousGames: [
                AnnotatedGame(
                    title: "Capablanca's Clean Technique",
                    players: "Jose Raul Capablanca vs. Frank Marshall",
                    event: "New York, 1918",
                    opening: "Queen's Gambit Declined",
                    summary: "A model strategic game showing how harmonious development becomes long-term pressure.",
                    moves: [
                        AnnotatedMove(san: "1.d4", note: "White claims central space."),
                        AnnotatedMove(san: "1...d5", note: "Black mirrors and contests the center."),
                        AnnotatedMove(san: "2.c4", note: "The gambit strikes at d5 immediately."),
                        AnnotatedMove(san: "2...e6", note: "Black supports the center and opens the dark bishop."),
                        AnnotatedMove(san: "3.Nc3", note: "White develops while increasing pressure."),
                        AnnotatedMove(san: "3...Nf6", note: "Black keeps pace in development.")
                    ]
                )
            ]
        )
    ]

    static let openings: [OpeningLine] = featuredOpenings + catalogOpenings

    static let standaloneGames: [AnnotatedGame] = [
        AnnotatedGame(
            title: "The Opera Game",
            players: "Paul Morphy vs. Duke Karl / Count Isouard",
            event: "Paris, 1858",
            opening: "Philidor Defense",
            summary: "A famous lesson in development, open lines, and why grabbing pawns while behind in development is dangerous.",
            moves: [
                AnnotatedMove(san: "1.e4", note: "Morphy opens actively."),
                AnnotatedMove(san: "1...e5", note: "Black mirrors."),
                AnnotatedMove(san: "2.Nf3", note: "Development with tempo."),
                AnnotatedMove(san: "2...d6", note: "A passive Philidor setup."),
                AnnotatedMove(san: "3.d4", note: "White opens the center while ahead in activity."),
                AnnotatedMove(san: "10.Nxb5!", note: "A forcing move that exposes the black king."),
                AnnotatedMove(san: "16.Qb8+!", note: "A final tactical blow that showcases coordination.")
            ]
        )
    ]

    static let drills: [Drill] = [
        Drill(
            title: "Mate In One",
            theme: "Checkmate Pattern",
            prompt: "White to move and finish immediately.",
            fen: "6k1/5ppp/8/8/8/5Q2/6PP/6K1 w - - 0 1",
            solutionSquares: ["a8"],
            coaching: [
                "Look for queen moves that remove every escape square.",
                "Check the king first, then count the flight squares."
            ]
        ),
        Drill(
            title: "Knight Fork",
            theme: "Fork",
            prompt: "White to move and find the knight jump that hits both king and queen.",
            fen: "6k1/8/4N3/8/8/8/5q2/6K1 w - - 0 1",
            solutionSquares: ["g7"],
            coaching: [
                "Knights fork best from centralized or advanced outposts.",
                "Scan all checks before searching quieter tactical ideas."
            ]
        ),
        Drill(
            title: "Break The Pin",
            theme: "Defensive Technique",
            prompt: "Black to move. Step out of the pin and prepare to challenge the center.",
            fen: "rnbqk2r/pppp1ppp/5n2/4p3/1bB1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 0 4",
            solutionSquares: ["e7"],
            coaching: [
                "Pinned pieces can still be defended by stepping the king connection away.",
                "Development and king safety often solve tactical discomfort."
            ]
        )
    ]
}
