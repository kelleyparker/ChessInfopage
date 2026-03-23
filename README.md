# Chess Academy for macOS

Native SwiftUI macOS study app covering:

- Piece movement and core rules
- Tactical themes and endgame lessons
- Opening guides with ideas, plans, and model games
- Famous annotated games
- Interactive drills on a live chessboard
- Functional move validation with turn order, castling, en passant, and promotion

## Run

```bash
swift run
```

## Build

```bash
swift build
```

## Project Layout

- `Package.swift`: Swift Package definition for macOS
- `Sources/Chess_MACOS Information App/ChessLearningApp.swift`: app entry point
- `Sources/Chess_MACOS Information App/ContentView.swift`: UI and board workspace
- `Sources/Chess_MACOS Information App/ChessEngine.swift`: board state and legal move engine
- `Sources/Chess_MACOS Information App/SampleData.swift`: lessons, openings, games, and drills
- `Sources/Chess_MACOS Information App/AppStore.swift`: app state and interaction logic
