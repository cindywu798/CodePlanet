import SwiftUI
import UIKit

enum SandboxMode: String, CaseIterable, Identifiable {
    case buildMap
    case codePlay

    var id: String { rawValue }
}

/// Free Creative Coding Studio: paint your own 6x6 world, snap any blocks, run live Python/Swift, and save creations!
struct SandboxTabView: View {
    @EnvironmentObject private var store: AppStore
    var loadDemoTemplate: Bool = false

    @State private var studioMode: SandboxMode = .buildMap
    @State private var projectId: UUID = UUID()
    @State private var projectName: String = ""
    @State private var grid: [[TileType]] = LevelCatalog.parseGrid([
        "......",
        "......",
        "..*...",
        "......",
        ".....G",
        "......"
    ])
    @State private var startPos: GridPos = GridPos(row: 5, col: 0)
    @State private var startDir: Direction = .right
    @State private var selectedBrush: TileType = .wall
    @State private var placingStart: Bool = false

    @State private var workspace = ProgramWorkspace()
    @State private var activeTab: WorkspaceTab = .main
    @State private var insertTarget: InsertTarget = .mainRoot
    @State private var editorMode: EditorViewMode = .blocks
    @State private var codeLanguage: CodeDisplayLanguage = .python

    @State private var currentStep = ExecutionStep(
        id: 0, activeBlockId: nil, pos: GridPos(row: 5, col: 0), dir: .right,
        collectedGems: [], toggledSwitches: [], gatesOpen: false,
        trail: [GridPos(row: 5, col: 0)], event: .start,
        message: LText(zh: "自由画地图，再写积木控制比特！", en: "Paint your own planet, then code Bit to explore it!")
    )
    @State private var isRunning = false
    @State private var playbackTask: Task<Void, Never>? = nil
    @State private var showSavedSheet = false
    @State private var toastText: String? = nil

    private let rows = 6
    private let cols = 6
    private var lang: AppLanguage { store.lang }

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        // Mode Segmented Switcher
                        HStack(spacing: 8) {
                            modeButton(.buildMap, icon: "paintbrush.fill", title: lang == .zhHans ? "1. 画地图画板" : "1. Map Painter")
                            modeButton(.codePlay, icon: "play.rectangle.fill", title: lang == .zhHans ? "2. 编程与运行" : "2. Code & Play")
                        }

                        // Interactive 6x6 Grid
                        StageGridView(
                            rows: rows,
                            cols: cols,
                            grid: grid,
                            step: currentStep,
                            robotStage: store.profile.robotStage,
                            headAccessory: store.profile.equippedHead,
                            neckAccessory: store.profile.equippedNeck,
                            mood: currentStep.event == .victory ? .cheering : (isRunning ? .coding : .happy),
                            onTapTile: { pos in
                                if studioMode == .buildMap {
                                    paintTile(at: pos)
                                }
                            }
                        )
                        .frame(height: 236)

                        if studioMode == .buildMap {
                            mapPainterTools
                        } else {
                            codePlayTools
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 12)
                    .padding(.bottom, 30)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
                }
            }

            if let toast = toastText {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color(hex: 0x0F172A).opacity(0.92)))
                        .padding(.bottom, 22)
                }
                .transition(.opacity)
            }
        }
        .sheet(isPresented: $showSavedSheet) {
            savedProjectsSheet
        }
        #if DEBUG
        .onAppear {
            if loadDemoTemplate && projectName.isEmpty {
                let templates = LevelCatalog.sandboxTemplates(.en)
                if templates.count > 1 {
                    loadProject(templates[1], asNewCopy: true)
                }
            }
        }
        #endif
        .onDisappear {
            playbackTask?.cancel()
        }
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(lang == .zhHans ? "自由创作工坊" : "Creative Coding Studio")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Text(lang == .zhHans ? "自制迷宫 · 全积木解锁 · 导出 Python 代码" : "Build levels · All blocks · Export Python")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
            }
            Spacer()

            Button {
                SoundManager.shared.playTap()
                showSavedSheet = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "folder.fill")
                    Text("\(store.profile.sandboxProjects.count)")
                }
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.blue)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Capsule().fill(AppTheme.blue.opacity(0.12)))
            }
            .buttonStyle(.plain)

            Button {
                saveCurrentProject()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "square.and.arrow.down.fill")
                    Text(lang == .zhHans ? "保存" : "Save")
                }
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(AppTheme.green))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.white)
        .overlay(Rectangle().fill(AppTheme.border).frame(height: 1), alignment: .bottom)
    }

    private func modeButton(_ mode: SandboxMode, icon: String, title: String) -> some View {
        let selected = studioMode == mode
        return Button {
            SoundManager.shared.playTap()
            stopAndResetPreview()
            studioMode = mode
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .bold))
                Text(title)
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
            }
            .foregroundColor(selected ? .white : AppTheme.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? AppTheme.blue : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(selected ? AppTheme.blueDeep : AppTheme.border, lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Map Painter Tools

    private var mapPainterTools: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Project title input
            HStack(spacing: 8) {
                Image(systemName: "pencil")
                    .foregroundColor(AppTheme.blue)
                TextField(lang == .zhHans ? "给你的作品起个名字（如：超级迷宫）" : "Name your creation (e.g. Mega Maze)", text: $projectName)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(AppTheme.border, lineWidth: 1.5))

            Text(lang == .zhHans ? "点击画笔再点上方格子铺设世界（再点一次比特可旋转朝向）" : "Pick a brush and tap the grid above to paint tiles")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)

            // Brushes grid
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 8)], spacing: 8) {
                // Robot Start Brush
                Button {
                    SoundManager.shared.playTap()
                    placingStart = true
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "cpu.fill")
                            .font(.system(size: 16, weight: .bold))
                        Text("Start (\(startDir.label(.en)))")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .lineLimit(1)
                    }
                    .foregroundColor(placingStart ? .white : AppTheme.blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(placingStart ? AppTheme.blue : Color.white)
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(placingStart ? AppTheme.blueDeep : AppTheme.border, lineWidth: 1.5))
                    )
                }
                .buttonStyle(.plain)

                ForEach(TileType.allCases, id: \.self) { tile in
                    let active = !placingStart && selectedBrush == tile
                    Button {
                        SoundManager.shared.playTap()
                        placingStart = false
                        selectedBrush = tile
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: tile.symbolName)
                                .font(.system(size: 16, weight: .bold))
                            Text(tile.title(lang))
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(active ? .white : AppTheme.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(active ? AppTheme.orange : Color.white)
                                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(active ? AppTheme.orangeDeep : AppTheme.border, lineWidth: 1.5))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            // Starter Templates Row
            VStack(alignment: .leading, spacing: 6) {
                Text(lang == .zhHans ? "一键套用创意模板" : "Starter Templates")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(LevelCatalog.sandboxTemplates(lang)) { tpl in
                            Button {
                                loadProject(tpl, asNewCopy: true)
                                showToast(lang == .zhHans ? "已加载模板：\(tpl.name)" : "Loaded template: \(tpl.name)")
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(AppTheme.violet)
                                    Text(tpl.name)
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundColor(AppTheme.textPrimary)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(Color.white)
                                        .overlay(Capsule().stroke(AppTheme.border, lineWidth: 1.5))
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .planetCard(cornerRadius: 20, padding: 14)
    }

    // MARK: - Code & Play Tools

    private var codePlayTools: some View {
        VStack(spacing: 10) {
            // Status banner + Run / Reset / Copy Code
            HStack(spacing: 8) {
                Button {
                    runSandbox()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isRunning ? "waveform" : "play.fill")
                        Text(isRunning ? (lang == .zhHans ? "运行中..." : "Running...") : (lang == .zhHans ? "运行作品" : "Run Creation"))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(fill: AppTheme.green, shadow: AppTheme.greenDeep, cornerRadius: 14, depth: 4, verticalPadding: 10))
                .disabled(isRunning)

                Button {
                    stopAndResetPreview()
                    SoundManager.shared.playTap()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(width: 44, height: 42)
                        .background(RoundedRectangle(cornerRadius: 13).fill(Color.white).overlay(RoundedRectangle(cornerRadius: 13).stroke(AppTheme.border, lineWidth: 1.5)))
                }
                .buttonStyle(.plain)

                Button {
                    let src = CodeInterpreter.plainSourceText(workspace: workspace, language: codeLanguage, includeFunctionHeader: !workspace.functionBlocks.isEmpty)
                    UIPasteboard.general.string = src
                    SoundManager.shared.playCoin()
                    showToast(lang == .zhHans ? "已复制 \(codeLanguage.title) 代码到剪贴板！" : "Copied \(codeLanguage.title) code!")
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.on.doc.fill")
                        Text(codeLanguage.title)
                    }
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.violet)
                    .padding(.horizontal, 11)
                    .frame(height: 42)
                    .background(RoundedRectangle(cornerRadius: 13).fill(AppTheme.violet.opacity(0.12)))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                Image(systemName: "bubble.left.fill")
                    .foregroundColor(AppTheme.blue)
                Text(currentStep.message.value(lang))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.white).overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.border, lineWidth: 1.5)))

            BlockEditorView(
                lang: lang,
                workspace: workspace,
                activeTab: activeTab,
                allowFunctionTab: true,
                insertTarget: insertTarget,
                editorMode: editorMode,
                codeLanguage: codeLanguage,
                activeBlockId: currentStep.activeBlockId,
                emittedLines: CodeInterpreter.emitCode(workspace: workspace, language: codeLanguage, includeFunctionHeader: true),
                allowedBlocks: BlockKind.allCases,
                parBlocks: nil,
                onSelectTab: { tab in
                    SoundManager.shared.playTap()
                    activeTab = tab
                    insertTarget = (tab == .main) ? .mainRoot : .functionRoot
                },
                onSelectTarget: { insertTarget = $0 },
                onAddBlock: { kind in
                    stopAndResetPreview()
                    SoundManager.shared.playBlockSnap()
                    HapticsManager.shared.tap()
                    let b = CodeBlock(kind: kind)
                    workspace.append(b, to: insertTarget)
                    if kind.isContainer { insertTarget = .containerThen(b.id) }
                },
                onDeleteBlock: { id in
                    stopAndResetPreview()
                    SoundManager.shared.playTap()
                    workspace.delete(blockID: id)
                },
                onMoveBlock: { id, off in
                    stopAndResetPreview()
                    workspace.move(blockID: id, offset: off)
                },
                onAdjustRepeat: { id, d in
                    stopAndResetPreview()
                    workspace.updateRepeatCount(blockID: id, delta: d)
                },
                onCycleCondition: { id in
                    stopAndResetPreview()
                    workspace.cycleCondition(blockID: id)
                },
                onChangeEditorMode: { editorMode = $0 },
                onChangeCodeLanguage: { codeLanguage = $0 },
                onClear: {
                    stopAndResetPreview()
                    workspace = ProgramWorkspace()
                    insertTarget = (activeTab == .main) ? .mainRoot : .functionRoot
                }
            )
        }
    }

    // MARK: - Actions

    private func paintTile(at pos: GridPos) {
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        if placingStart {
            if startPos == pos {
                startDir = startDir.turnedRight
            } else {
                startPos = pos
                grid[pos.row][pos.col] = .empty
            }
            stopAndResetPreview()
            return
        }

        if selectedBrush == .goal {
            // Ensure only 1 goal exists for clarity
            for r in 0..<rows {
                for c in 0..<cols where grid[r][c] == .goal {
                    grid[r][c] = .empty
                }
            }
        }
        grid[pos.row][pos.col] = selectedBrush
        stopAndResetPreview()
    }

    private func stopAndResetPreview() {
        playbackTask?.cancel()
        playbackTask = nil
        isRunning = false
        currentStep = ExecutionStep(
            id: 0, activeBlockId: nil, pos: startPos, dir: startDir,
            collectedGems: [], toggledSwitches: [], gatesOpen: false,
            trail: [startPos], event: .start,
            message: LText(zh: "点击「运行作品」测试你的地图和代码！", en: "Tap Run Creation to test your world and blocks!")
        )
    }

    private func runSandbox() {
        guard !workspace.mainBlocks.isEmpty else {
            SoundManager.shared.playError()
            showToast(lang == .zhHans ? "请先添加几块编程积木！" : "Add some blocks first!")
            return
        }
        stopAndResetPreview()
        let result = CodeInterpreter.run(grid: grid, rows: rows, cols: cols, startPos: startPos, startDir: startDir, workspace: workspace)
        store.recordCodeRun(blocksCount: workspace.totalBlockCount)
        isRunning = true

        playbackTask = Task {
            for idx in 1..<result.steps.count {
                if Task.isCancelled { return }
                try? await Task.sleep(nanoseconds: 280_000_000)
                if Task.isCancelled { return }
                let step = result.steps[idx]
                await MainActor.run {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) {
                        currentStep = step
                    }
                    switch step.event {
                    case .moved, .turned: SoundManager.shared.playStep()
                    case .jumped: SoundManager.shared.playJump()
                    case .collectedGem: SoundManager.shared.playGem()
                    case .toggledSwitch: SoundManager.shared.playSwitch()
                    case .teleported: SoundManager.shared.playTeleport()
                    case .victory: SoundManager.shared.playVictory(); HapticsManager.shared.success()
                    case .bumpedWall, .fellInWater, .hitLockedGate, .outOfBounds, .infiniteLoop:
                        SoundManager.shared.playError(); HapticsManager.shared.error()
                    default: break
                    }
                }
            }
            await MainActor.run {
                isRunning = false
            }
        }
    }

    private func saveCurrentProject() {
        let trimmed = projectName.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = trimmed.isEmpty ? (lang == .zhHans ? "我的星球 #\(store.profile.sandboxProjects.count + 1)" : "My Planet #\(store.profile.sandboxProjects.count + 1)") : trimmed
        let proj = SandboxProject(
            id: projectId,
            name: title,
            rows: rows,
            cols: cols,
            grid: grid,
            startPos: startPos,
            startDir: startDir,
            mainBlocks: workspace.mainBlocks,
            functionBlocks: workspace.functionBlocks
        )
        store.saveSandboxProject(proj)
        projectName = title
        SoundManager.shared.playVictory()
        HapticsManager.shared.success()
        showToast(lang == .zhHans ? "作品「\(title)」已保存！" : "Saved '\(title)'!")
    }

    private func loadProject(_ proj: SandboxProject, asNewCopy: Bool) {
        stopAndResetPreview()
        projectId = asNewCopy ? UUID() : proj.id
        projectName = proj.name
        grid = proj.grid
        startPos = proj.startPos
        startDir = proj.startDir
        workspace = ProgramWorkspace(mainBlocks: proj.mainBlocks, functionBlocks: proj.functionBlocks)
        stopAndResetPreview()
    }

    private func showToast(_ text: String) {
        withAnimation { toastText = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation { toastText = nil }
        }
    }

    // MARK: - Saved Projects Sheet

    private var savedProjectsSheet: some View {
        NavigationStack {
            Group {
                if store.profile.sandboxProjects.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "cube.transparent")
                            .font(.system(size: 46))
                            .foregroundColor(AppTheme.textSecondary.opacity(0.5))
                        Text(lang == .zhHans ? "还没有保存的作品哦！画一个地图点右上角「保存」吧！" : "No saved worlds yet! Paint a map and tap Save!")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                    }
                } else {
                    List {
                        ForEach(store.profile.sandboxProjects) { proj in
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(proj.name)
                                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                                    Text("\(proj.mainBlocks.count) \(lang == .zhHans ? "主积木" : "main blocks")")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                Spacer()
                                Button(lang == .zhHans ? "打开" : "Load") {
                                    loadProject(proj, asNewCopy: false)
                                    showSavedSheet = false
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                        .onDelete { offsets in
                            for idx in offsets {
                                store.deleteSandboxProject(id: store.profile.sandboxProjects[idx].id)
                            }
                        }
                    }
                }
            }
            .navigationTitle(lang == .zhHans ? "我的创客作品库" : "My Creations")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(lang == .zhHans ? "完成" : "Done") { showSavedSheet = false }
                }
            }
        }
    }
}
