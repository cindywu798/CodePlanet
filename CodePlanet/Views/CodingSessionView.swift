import SwiftUI

/// Full-screen interactive coding puzzle player with live grid, Bit coach, step debugger, block/code editor, and victory celebration.
struct CodingSessionView: View {
    let mode: CodeSessionMode
    @ObservedObject var store: AppStore
    var onOpenAILab: (() -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm: CodingSessionViewModel

    @MainActor
    init(
        mode: CodeSessionMode,
        store: AppStore,
        onOpenAILab: (() -> Void)? = nil
    ) {
        self.mode = mode
        self.store = store
        self.onOpenAILab = onOpenAILab
        self._vm = StateObject(wrappedValue: CodingSessionViewModel(mode: mode, store: store))
    }

    #if DEBUG
    @MainActor
    init(
        mode: CodeSessionMode,
        store: AppStore,
        demoBlocks: [CodeBlock],
        demoEditorMode: EditorViewMode,
        demoSteps: Int
    ) {
        self.mode = mode
        self.store = store
        self.onOpenAILab = nil
        let viewModel = CodingSessionViewModel(mode: mode, store: store)
        viewModel.preloadScreenshotDemo(mainBlocks: demoBlocks, editorMode: demoEditorMode, stepForwardCount: demoSteps)
        self._vm = StateObject(wrappedValue: viewModel)
    }
    #endif

    private var lang: AppLanguage { store.lang }
    private var level: CodingLevel { vm.level }

    private var nextCampaignLevel: CodingLevel? {
        guard case .level(let current) = vm.mode else { return nil }
        let list = LevelCatalog.levels(for: current.grade)
        guard let idx = list.firstIndex(where: { $0.id == current.id }), idx + 1 < list.count else {
            return nil
        }
        return list[idx + 1]
    }

    var body: some View {
        ScrollViewReader { proxy in
            ZStack {
                LinearGradient(
                    colors: [Color(hex: level.grade.softBgHex), AppTheme.canvas],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 10) {
                    topBar

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 10) {
                            Color.clear
                                .frame(height: 0)
                                .id("sessionTop")

                            // Interactive Planet Stage Grid
                            ZStack(alignment: .topTrailing) {
                                StageGridView(
                                    rows: level.rows,
                                    cols: level.cols,
                                    grid: level.grid,
                                    step: vm.currentStep,
                                    robotStage: store.profile.robotStage,
                                    headAccessory: store.profile.equippedHead,
                                    neckAccessory: store.profile.equippedNeck,
                                    mood: vm.robotMood
                                )
                                .id(level.id)
                                .frame(height: 224)

                                // Gem counter badge
                                if level.totalGems > 0 {
                                    HStack(spacing: 4) {
                                        Image(systemName: "diamond.fill")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(Color(hex: 0xF59E0B))
                                        Text("\(vm.currentStep.collectedGems.count)/\(level.totalGems)")
                                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                                            .foregroundColor(AppTheme.textPrimary)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Capsule().fill(Color.white.opacity(0.95)))
                                    .shadow(color: Color.black.opacity(0.08), radius: 4, y: 2)
                                    .padding(8)
                                }
                            }

                            // Bit Coach Speech Bubble + Hint Toggle
                            coachBubble

                            // Execution Controls (Run, Step, Speed, Reset)
                            controlBar

                            // Block & Python/Swift Editor
                            BlockEditorView(
                                lang: lang,
                                workspace: vm.workspace,
                                activeTab: vm.activeTab,
                                allowFunctionTab: level.allowFunctionTab,
                                insertTarget: vm.insertTarget,
                                editorMode: vm.editorMode,
                                codeLanguage: vm.codeLanguage,
                                activeBlockId: vm.currentStep.activeBlockId,
                                emittedLines: vm.emittedLines,
                                allowedBlocks: level.allowedBlocks,
                                parBlocks: level.parBlocks,
                                onSelectTab: { vm.selectWorkspaceTab($0) },
                                onSelectTarget: { vm.selectTarget($0) },
                                onAddBlock: { vm.addBlock($0) },
                                onDeleteBlock: { vm.deleteBlock(id: $0) },
                                onMoveBlock: { vm.moveBlock(id: $0, offset: $1) },
                                onAdjustRepeat: { vm.adjustRepeat(id: $0, delta: $1) },
                                onCycleCondition: { vm.cycleCondition(id: $0) },
                                onChangeEditorMode: {
                                    SoundManager.shared.playTap()
                                    vm.editorMode = $0
                                },
                                onChangeCodeLanguage: {
                                    SoundManager.shared.playTap()
                                    vm.codeLanguage = $0
                                },
                                onClear: { vm.clearProgram() }
                            )
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 22)
                        .frame(maxWidth: 640)
                        .frame(maxWidth: .infinity)
                    }
                }

                if let summary = vm.rewardSummary {
                    victoryOverlay(summary: summary, scrollProxy: proxy)
                }
            }
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                SoundManager.shared.playTap()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .black))
                    .foregroundColor(AppTheme.textSecondary)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color.white))
                    .overlay(Circle().stroke(AppTheme.border, lineWidth: 1.5))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(level.title.value(lang))
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                        .lineLimit(1)
                    Text(level.conceptTag.value(lang))
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: level.grade.deepHex))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color(hex: level.grade.primaryHex).opacity(0.16)))
                }
                if level.isDebugLevel {
                    Text(lang == .zhHans ? "捉虫模式：找出程序里的 Bug 并修好它！" : "Debug Mode: Spot and fix the bug!")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.coral)
                }
            }

            Spacer()

            Button {
                SoundManager.shared.playTap()
                withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                    vm.showHint.toggle()
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: 13, weight: .bold))
                    Text(lang == .zhHans ? "提示" : "Hint")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                }
                .foregroundColor(AppTheme.goldDeep)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(AppTheme.gold.opacity(0.20)))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.96))
        .overlay(Rectangle().fill(AppTheme.border).frame(height: 1), alignment: .bottom)
    }

    // MARK: - Coach Speech Bubble

    private var coachBubble: some View {
        let isError: Bool = {
            if case .failed = vm.lastOutcome { return true }
            return false
        }()

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                RobotMascotView(
                    stage: store.profile.robotStage,
                    headAccessory: store.profile.equippedHead,
                    neckAccessory: store.profile.equippedNeck,
                    mood: vm.robotMood,
                    size: 42
                )

                Text(vm.statusBanner.value(lang))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(isError ? AppTheme.coralDeep : AppTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }

            if vm.showHint {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "lightbulb.max.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppTheme.goldDeep)
                        .padding(.top, 1)
                    Text(level.hint.value(lang))
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: 0x854D0E))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color(hex: 0xFEF9C3))
                )
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isError ? Color(hex: 0xFEF2F2) : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(isError ? AppTheme.coral.opacity(0.5) : AppTheme.border, lineWidth: 1.5)
                )
        )
    }

    // MARK: - Controls

    private var controlBar: some View {
        HStack(spacing: 8) {
            Button {
                vm.runProgram()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: vm.isRunning ? "waveform" : "play.fill")
                    Text(vm.isRunning ? (lang == .zhHans ? "运行中..." : "Running...") : (lang == .zhHans ? "运行程序" : "Run Code"))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(
                fill: AppTheme.green,
                shadow: AppTheme.greenDeep,
                cornerRadius: 14,
                depth: 4,
                verticalPadding: 10
            ))
            .disabled(vm.isRunning)

            Button {
                vm.stepForwardOnce()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "forward.frame.fill")
                    Text(lang == .zhHans ? "单步" : "Step")
                }
            }
            .buttonStyle(ChunkyButtonStyle(
                fill: AppTheme.blue,
                shadow: AppTheme.blueDeep,
                cornerRadius: 14,
                depth: 4,
                verticalPadding: 10,
                horizontalPadding: 12
            ))

            Button {
                SoundManager.shared.playTap()
                vm.fastSpeed.toggle()
            } label: {
                Text(vm.fastSpeed ? "2×" : "1×")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(vm.fastSpeed ? .white : AppTheme.textPrimary)
                    .frame(width: 40, height: 42)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(vm.fastSpeed ? AppTheme.violet : Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .stroke(vm.fastSpeed ? AppTheme.violetDeep : AppTheme.border, lineWidth: 1.5)
                            )
                    )
            }
            .buttonStyle(.plain)

            Button {
                vm.resetBoard()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(width: 42, height: 42)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .stroke(AppTheme.border, lineWidth: 1.5)
                            )
                    )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Victory Overlay

    private func victoryOverlay(summary: SessionRewardSummary, scrollProxy: ScrollViewProxy) -> some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()

            VStack(spacing: 16) {
                RobotMascotView(
                    stage: store.profile.robotStage,
                    headAccessory: store.profile.equippedHead,
                    neckAccessory: store.profile.equippedNeck,
                    mood: .cheering,
                    size: 108
                )

                Text("Awesome! Mission Cleared!")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)

                // Stars row
                HStack(spacing: 10) {
                    ForEach(1...3, id: \.self) { idx in
                        Image(systemName: idx <= summary.stars ? "star.fill" : "star")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(idx <= summary.stars ? AppTheme.gold : Color(hex: 0xCBD5E1))
                            .shadow(color: idx <= summary.stars ? AppTheme.gold.opacity(0.4) : .clear, radius: 4)
                    }
                }

                // Efficiency & rewards
                HStack(spacing: 10) {
                    rewardPill(icon: "cube.fill", color: AppTheme.blue, text: "\(summary.blocksUsed)/\(summary.parBlocks) blk")
                    rewardPill(icon: "sparkles", color: AppTheme.violet, text: "+\(summary.xpEarned) XP")
                    rewardPill(icon: "bitcoinsign.circle.fill", color: AppTheme.orange, text: "+\(summary.coinsEarned)")
                }

                if summary.batteryEarned {
                    HStack(spacing: 6) {
                        Image(systemName: "battery.100.bolt")
                            .foregroundColor(AppTheme.green)
                        Text("First Clear Bonus: +1 Energy Battery!")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.greenDeep)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(AppTheme.green.opacity(0.14)))
                }

                VStack(spacing: 10) {
                    if level.opensAILab, let openLab = onOpenAILab {
                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                                openLab()
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "brain.head.profile")
                                Text("Open AI Classifier Lab")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(ChunkyButtonStyle(fill: AppTheme.violet, shadow: AppTheme.violetDeep))
                    }

                    if let nextLvl = nextCampaignLevel {
                        Button {
                            SoundManager.shared.playTap()
                            HapticsManager.shared.tap()
                            withAnimation(.easeInOut(duration: 0.2)) {
                                vm.load(mode: .level(nextLvl))
                            }
                            scrollProxy.scrollTo("sessionTop", anchor: .top)
                        } label: {
                            HStack(spacing: 6) {
                                Text("Next: \(nextLvl.title.en)")
                                Image(systemName: "arrow.right.circle.fill")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(ChunkyButtonStyle(fill: AppTheme.green, shadow: AppTheme.greenDeep))
                    }

                    Button {
                        SoundManager.shared.playTap()
                        dismiss()
                    } label: {
                        Text("Back to Map")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ChunkyButtonStyle(
                        fill: Color(hex: 0xEEF4FB),
                        shadow: Color(hex: 0xCBD5E1),
                        foreground: AppTheme.textPrimary
                    ))
                }
            }
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.18), radius: 22, y: 10)
            )
            .padding(.horizontal, 24)
            .frame(maxWidth: 440)
        }
    }

    private func rewardPill(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(color)
            Text(text)
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color(hex: 0xF1F5F9)))
    }
}
