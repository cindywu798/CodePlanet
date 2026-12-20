import SwiftUI

@main
struct CodePlanetApp: App {
    @StateObject private var store: AppStore

    @MainActor
    init() {
        let appStore = AppStore()
        #if DEBUG
        if Self.screenshotScreen != nil {
            appStore.applyScreenshotDemoProfile()
        }
        #endif
        _store = StateObject(wrappedValue: appStore)
    }

    #if DEBUG
    private static var screenshotScreen: String? {
        let args = ProcessInfo.processInfo.arguments
        if let idx = args.firstIndex(of: "-screenshotScreen"), idx + 1 < args.count {
            return args[idx + 1]
        }
        return nil
    }
    #endif

    var body: some Scene {
        WindowGroup {
            rootView
                .environmentObject(store)
                .preferredColorScheme(.light)
        }
    }

    @ViewBuilder
    private var rootView: some View {
        #if DEBUG
        switch Self.screenshotScreen {
        case "01_map":
            ContentView(initialTab: .map)
        case "02_blocks":
            makeBlocksDemo()
        case "03_python":
            makePythonDemo()
        case "04_ailab":
            AILabView(store: store, prefillDemo: true)
        case "05_studio":
            ContentView(initialTab: .sandbox, demoSandbox: true)
        case "06_buddy":
            ContentView(initialTab: .buddy)
        default:
            ContentView()
        }
        #else
        ContentView()
        #endif
    }

    #if DEBUG
    @MainActor
    private func makeBlocksDemo() -> some View {
        let lvl = LevelCatalog.levels(for: .grade2).first(where: { $0.id == "g2_u1_s2" }) ?? LevelCatalog.levels(for: .grade1)[0]
        return CodingSessionView(
            mode: .level(lvl),
            store: store,
            demoBlocks: [
                CodeBlock(kind: .repeatTimes, repeatCount: 3, children: [
                    CodeBlock(kind: .moveForward),
                    CodeBlock(kind: .turnRight),
                    CodeBlock(kind: .moveForward),
                    CodeBlock(kind: .turnLeft)
                ])
            ],
            demoEditorMode: .blocks,
            demoSteps: 5
        )
    }

    @MainActor
    private func makePythonDemo() -> some View {
        let lvl = LevelCatalog.levels(for: .grade5).first(where: { $0.id == "g5_u1_s2" }) ?? LevelCatalog.levels(for: .grade5)[0]
        return CodingSessionView(
            mode: .level(lvl),
            store: store,
            demoBlocks: [
                CodeBlock(kind: .repeatTimes, repeatCount: 3, children: [
                    CodeBlock(kind: .repeatTimes, repeatCount: 3, children: [
                        CodeBlock(kind: .moveForward)
                    ]),
                    CodeBlock(kind: .turnRight)
                ])
            ],
            demoEditorMode: .dual,
            demoSteps: 3
        )
    }
    #endif
}
