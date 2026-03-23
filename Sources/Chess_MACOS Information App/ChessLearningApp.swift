import SwiftUI

@main
struct ChessLearningApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup("Chess Academy") {
            ContentView(store: store)
                .frame(minWidth: 1180, minHeight: 760)
        }
        .defaultSize(width: 1360, height: 860)
    }
}
