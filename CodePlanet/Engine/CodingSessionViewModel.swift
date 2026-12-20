import Foundation
import SwiftUI

enum EditorViewMode: String, CaseIterable, Identifiable {
    case blocks
    case dual
    case code

    var id: String { rawValue }

    func title(_ lang: AppLanguage) -> String {
        switch self {
        case .blocks: return lang == .zhHans ? "积木" : "Blocks"
        case .dual: return lang == .zhHans ? "双屏" : "Split"
        case .code: return lang == .zhHans ? "代码" : "Code"
        }
    }
}

enum WorkspaceTab: String, CaseIterable, Identifiable {
    case main
    case functionF1

    var id: String { rawValue }

    func title(_ lang: AppLanguage) -> String {
        switch self {
        case .main: return lang == .zhHans ? "主程序 Main" : "Main"
        case .functionF1: return lang == .zhHans ? "函数 F1" : "Func F1"
        }
    }
}

struct SessionRewardSummary: Equatable {
    let stars: Int
    let blocksUsed: Int
    let parBlocks: Int
    let xpEarned: Int
    let coinsEarned: Int
    let batteryEarned: Bool
}

/// ViewModel powering animated block execution, single-stepping, code highlighting, and level completion.
@MainActor
final class CodingSessionViewModel: ObservableObject {
    @Published var mode: CodeSessionMode
    @Published var level: CodingLevel
    private unowned let store: AppStore

    @Published var workspace: ProgramWorkspace
    @Published var activeTab: WorkspaceTab = .main
    @Published var insertTarget: InsertTarget = .mainRoot
    @Published var editorMode: EditorViewMode
    @Published var codeLanguage: CodeDisplayLanguage = .python
    @Published var fastSpeed: Bool = false

    @Published var currentStep: ExecutionStep
    @Published var isRunning: Bool = false
    @Published var hasFinishedRun: Bool = false
    @Published var lastOutcome: ExecutionOutcome? = nil
    @Published var statusBanner: LText
    @Published var showHint: Bool = false
    @Published var rewardSummary: SessionRewardSummary? = nil
    @Published var stepIndex: Int = 0
    @Published var totalStepsCount: Int = 1

    private var trace: ExecutionResult? = nil
    private var playbackTask: Task<Void, Never>? = nil

    init(mode: CodeSessionMode, store: AppStore) {
        self.mode = mode
        self.level = mode.level
        self.store = store
        self.workspace = ProgramWorkspace(
            mainBlocks: mode.level.starterMainBlocks,
            functionBlocks: mode.level.starterFunctionBlocks
        )
        self.editorMode = mode.level.grade.defaultsToDualCodeView ? .dual : .blocks
        self.currentStep = ExecutionStep(
            id: 0,
            activeBlockId: nil,
            pos: mode.level.startPos,
            dir: mode.level.startDir,
            collectedGems: [],
            toggledSwitches: [],
            gatesOpen: false,
            trail: [mode.level.startPos],
            event: .start,
            message: mode.level.objective
        )
        self.statusBanner = mode.level.objective
    }

    deinit {
        playbackTask?.cancel()
    }

    func load(mode newMode: CodeSessionMode) {
        playbackTask?.cancel()
        playbackTask = nil
        mode = newMode
        level = newMode.level
        workspace = ProgramWorkspace(
            mainBlocks: newMode.level.starterMainBlocks,
            functionBlocks: newMode.level.starterFunctionBlocks
        )
        activeTab = .main
        insertTarget = .mainRoot
        editorMode = newMode.level.grade.defaultsToDualCodeView ? .dual : .blocks
        isRunning = false
        hasFinishedRun = false
        lastOutcome = nil
        trace = nil
        stepIndex = 0
        totalStepsCount = 1
        showHint = false
        rewardSummary = nil
        currentStep = ExecutionStep(
            id: 0,
            activeBlockId: nil,
            pos: newMode.level.startPos,
            dir: newMode.level.startDir,
            collectedGems: [],
            toggledSwitches: [],
            gatesOpen: false,
            trail: [newMode.level.startPos],
            event: .start,
            message: newMode.level.objective
        )
        statusBanner = newMode.level.objective
    }

    #if DEBUG
    func preloadScreenshotDemo(mainBlocks: [CodeBlock], editorMode overrideMode: EditorViewMode, stepForwardCount: Int) {
        workspace = ProgramWorkspace(mainBlocks: mainBlocks, functionBlocks: level.starterFunctionBlocks)
        editorMode = overrideMode
        if stepForwardCount > 0 {
            let result = CodeInterpreter.run(
                grid: level.grid,
                rows: level.rows,
                cols: level.cols,
                startPos: level.startPos,
                startDir: level.startDir,
                workspace: workspace
            )
            let clampedIdx = min(stepForwardCount, max(0, result.steps.count - 1))
            trace = result
            totalStepsCount = result.steps.count
            stepIndex = clampedIdx
            currentStep = result.steps[clampedIdx]
            statusBanner = result.steps[clampedIdx].message
        }
    }
    #endif

    var emittedLines: [EmittedCodeLine] {
        CodeInterpreter.emitCode(
            workspace: workspace,
            language: codeLanguage,
            includeFunctionHeader: level.allowFunctionTab
        )
    }

    var robotMood: RobotMood {
        if let outcome = lastOutcome {
            switch outcome {
            case .victory: return .cheering
            case .failed: return .shocked
            case .incomplete: return .thinking
            }
        }
        return isRunning ? .coding : .happy
    }

    // MARK: - Block Editing

    func selectWorkspaceTab(_ tab: WorkspaceTab) {
        SoundManager.shared.playTap()
        activeTab = tab
        insertTarget = (tab == .main) ? .mainRoot : .functionRoot
    }

    func selectTarget(_ target: InsertTarget) {
        SoundManager.shared.playTap()
        insertTarget = target
    }

    func addBlock(_ kind: BlockKind) {
        stopPlaybackAndResetBoard()
        SoundManager.shared.playBlockSnap()
        HapticsManager.shared.tap()

        let defaultCond: SensorCondition
        if level.grid.flatMap({ $0 }).contains(.water) && !level.allowedBlocks.contains(.toggleSwitch) {
            defaultCond = .waterAhead
        } else {
            defaultCond = .wallAhead
        }

        let newBlock = CodeBlock(kind: kind, repeatCount: 3, condition: defaultCond)
        workspace.append(newBlock, to: insertTarget)

        // Automatically target inside newly added container blocks so kids can immediately fill them!
        if kind.isContainer {
            insertTarget = .containerThen(newBlock.id)
        }
    }

    func deleteBlock(id: UUID) {
        stopPlaybackAndResetBoard()
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        workspace.delete(blockID: id)
        if case .containerThen(let cid) = insertTarget, !workspace.contains(blockID: cid) {
            insertTarget = (activeTab == .main) ? .mainRoot : .functionRoot
        }
        if case .containerElse(let cid) = insertTarget, !workspace.contains(blockID: cid) {
            insertTarget = (activeTab == .main) ? .mainRoot : .functionRoot
        }
    }

    func moveBlock(id: UUID, offset: Int) {
        stopPlaybackAndResetBoard()
        SoundManager.shared.playTap()
        workspace.move(blockID: id, offset: offset)
    }

    func adjustRepeat(id: UUID, delta: Int) {
        stopPlaybackAndResetBoard()
        SoundManager.shared.playTap()
        workspace.updateRepeatCount(blockID: id, delta: delta)
    }

    func cycleCondition(id: UUID) {
        stopPlaybackAndResetBoard()
        SoundManager.shared.playTap()
        workspace.cycleCondition(blockID: id)
    }

    func clearProgram() {
        stopPlaybackAndResetBoard()
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        workspace = ProgramWorkspace(
            mainBlocks: level.starterMainBlocks,
            functionBlocks: level.starterFunctionBlocks
        )
        insertTarget = (activeTab == .main) ? .mainRoot : .functionRoot
    }

    // MARK: - Execution Controls

    func resetBoard() {
        stopPlaybackAndResetBoard()
        SoundManager.shared.playTap()
    }

    private func stopPlaybackAndResetBoard() {
        playbackTask?.cancel()
        playbackTask = nil
        isRunning = false
        hasFinishedRun = false
        lastOutcome = nil
        trace = nil
        stepIndex = 0
        totalStepsCount = 1
        currentStep = ExecutionStep(
            id: 0,
            activeBlockId: nil,
            pos: level.startPos,
            dir: level.startDir,
            collectedGems: [],
            toggledSwitches: [],
            gatesOpen: false,
            trail: [level.startPos],
            event: .start,
            message: level.objective
        )
        statusBanner = level.objective
    }

    func runProgram() {
        guard !workspace.mainBlocks.isEmpty else {
            SoundManager.shared.playError()
            HapticsManager.shared.error()
            statusBanner = LText(
                zh: "主程序还是空的哦！点击下方彩色积木开始拼程序吧！",
                en: "Main program is empty! Tap colorful blocks below to start coding!"
            )
            return
        }

        stopPlaybackAndResetBoard()
        let result = CodeInterpreter.run(
            grid: level.grid,
            rows: level.rows,
            cols: level.cols,
            startPos: level.startPos,
            startDir: level.startDir,
            workspace: workspace
        )
        store.recordCodeRun(blocksCount: workspace.totalBlockCount)
        trace = result
        totalStepsCount = result.steps.count
        isRunning = true

        playbackTask = Task { [weak self] in
            guard let self else { return }
            for idx in 1..<result.steps.count {
                if Task.isCancelled { return }
                let delayMs: UInt64 = self.fastSpeed ? 170 : 380
                try? await Task.sleep(nanoseconds: delayMs * 1_000_000)
                if Task.isCancelled { return }
                self.applyStep(result.steps[idx], index: idx)
            }
            self.finishRun(with: result)
        }
    }

    func stepForwardOnce() {
        guard !workspace.mainBlocks.isEmpty else {
            SoundManager.shared.playError()
            statusBanner = LText(zh: "请先在主程序里添加积木再单步调试！", en: "Add blocks to Main before stepping!")
            return
        }

        if isRunning {
            playbackTask?.cancel()
            playbackTask = nil
            isRunning = false
        }

        if trace == nil || hasFinishedRun {
            stopPlaybackAndResetBoard()
            let result = CodeInterpreter.run(
                grid: level.grid,
                rows: level.rows,
                cols: level.cols,
                startPos: level.startPos,
                startDir: level.startDir,
                workspace: workspace
            )
            store.recordCodeRun(blocksCount: workspace.totalBlockCount)
            trace = result
            totalStepsCount = result.steps.count
        }

        guard let result = trace else { return }
        let nextIdx = stepIndex + 1
        if nextIdx < result.steps.count {
            applyStep(result.steps[nextIdx], index: nextIdx)
            if nextIdx == result.steps.count - 1 {
                finishRun(with: result)
            }
        }
    }

    private func applyStep(_ step: ExecutionStep, index: Int) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
            currentStep = step
            stepIndex = index
            statusBanner = step.message
        }
        switch step.event {
        case .moved, .turned:
            SoundManager.shared.playStep()
        case .jumped:
            SoundManager.shared.playJump()
            HapticsManager.shared.tap()
        case .collectedGem:
            SoundManager.shared.playGem()
            HapticsManager.shared.impact()
        case .toggledSwitch:
            SoundManager.shared.playSwitch()
            HapticsManager.shared.impact()
        case .teleported:
            SoundManager.shared.playTeleport()
            HapticsManager.shared.impact()
        case .bumpedWall, .fellInWater, .hitLockedGate, .outOfBounds, .infiniteLoop:
            SoundManager.shared.playError()
            HapticsManager.shared.error()
        case .victory:
            SoundManager.shared.playVictory()
            HapticsManager.shared.success()
        default:
            break
        }
    }

    private func finishRun(with result: ExecutionResult) {
        isRunning = false
        hasFinishedRun = true
        lastOutcome = result.outcome
        statusBanner = result.finalMessage

        switch result.outcome {
        case .victory:
            let used = workspace.totalBlockCount
            let stars: Int
            if used <= level.parBlocks {
                stars = 3
            } else if used <= level.parBlocks + 3 {
                stars = 2
            } else {
                stars = 1
            }
            let reward = store.recordLevelWin(mode: mode, stars: stars, blocksUsed: used)
            rewardSummary = SessionRewardSummary(
                stars: stars,
                blocksUsed: used,
                parBlocks: level.parBlocks,
                xpEarned: reward.xpEarned,
                coinsEarned: reward.coinsEarned,
                batteryEarned: reward.batteryEarned
            )
        case .failed, .incomplete:
            if case .level = mode {
                store.spendHeartOnMistake()
            }
        }
    }
}
