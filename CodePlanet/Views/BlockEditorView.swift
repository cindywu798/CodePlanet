import SwiftUI

/// Visual nested block editor + live syntax-highlighted Python/Swift code viewer.
struct BlockEditorView: View {
    let lang: AppLanguage
    let workspace: ProgramWorkspace
    let activeTab: WorkspaceTab
    let allowFunctionTab: Bool
    let insertTarget: InsertTarget
    let editorMode: EditorViewMode
    let codeLanguage: CodeDisplayLanguage
    let activeBlockId: UUID?
    let emittedLines: [EmittedCodeLine]
    let allowedBlocks: [BlockKind]
    let parBlocks: Int?

    let onSelectTab: (WorkspaceTab) -> Void
    let onSelectTarget: (InsertTarget) -> Void
    let onAddBlock: (BlockKind) -> Void
    let onDeleteBlock: (UUID) -> Void
    let onMoveBlock: (UUID, Int) -> Void
    let onAdjustRepeat: (UUID, Int) -> Void
    let onCycleCondition: (UUID) -> Void
    let onChangeEditorMode: (EditorViewMode) -> Void
    let onChangeCodeLanguage: (CodeDisplayLanguage) -> Void
    let onClear: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            // Toolbar: Mode switcher (Blocks / Split / Code) + Block count pill + Clear
            HStack(spacing: 8) {
                HStack(spacing: 2) {
                    ForEach(EditorViewMode.allCases) { m in
                        Button {
                            onChangeEditorMode(m)
                        } label: {
                            Text(m.title(lang))
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(editorMode == m ? .white : AppTheme.textSecondary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    Capsule().fill(editorMode == m ? AppTheme.blue : Color.clear)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(3)
                .background(Capsule().fill(Color(hex: 0xE2EAF2)))

                Spacer()

                if let par = parBlocks {
                    let count = workspace.totalBlockCount
                    let good = count <= par
                    HStack(spacing: 4) {
                        Image(systemName: "cube.fill")
                            .font(.system(size: 11, weight: .bold))
                        Text("\(count)/\(par)")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                    }
                    .foregroundColor(good ? AppTheme.greenDeep : AppTheme.orangeDeep)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Capsule().fill((good ? AppTheme.green : AppTheme.orange).opacity(0.14)))
                }

                Button(action: onClear) {
                    Image(systemName: "trash")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppTheme.textSecondary)
                        .padding(7)
                        .background(Circle().fill(Color(hex: 0xEEF4FB)))
                }
                .buttonStyle(.plain)
            }

            // Function F1 Tab Switcher (when enabled)
            if allowFunctionTab {
                HStack(spacing: 8) {
                    ForEach(WorkspaceTab.allCases) { tab in
                        let selected = activeTab == tab
                        Button {
                            onSelectTab(tab)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: tab == .main ? "play.rectangle.fill" : "wand.and.stars")
                                    .font(.system(size: 12, weight: .bold))
                                Text(tab.title(lang))
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                Text("(\(tab == .main ? workspace.mainBlocks.count : workspace.functionBlocks.count))")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .opacity(0.8)
                            }
                            .foregroundColor(selected ? .white : AppTheme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(selected ? (tab == .main ? AppTheme.blue : AppTheme.pink) : Color(hex: 0xEEF4FB))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Editor Workspace Area (Blocks, Dual Split, or Code)
            Group {
                switch editorMode {
                case .blocks:
                    blocksCanvas
                case .code:
                    codeCanvas
                case .dual:
                    HStack(spacing: 8) {
                        blocksCanvas
                        codeCanvas
                    }
                }
            }
            .frame(minHeight: 155, maxHeight: 230)

            // Block Palette (Tap to snap into active target)
            paletteBar
        }
    }

    // MARK: - Blocks Canvas

    private var currentRootBlocks: [CodeBlock] {
        activeTab == .main ? workspace.mainBlocks : workspace.functionBlocks
    }

    private var rootTarget: InsertTarget {
        activeTab == .main ? .mainRoot : .functionRoot
    }

    private var blocksCanvas: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 6) {
                // Header to return insertion cursor to root
                Button {
                    onSelectTarget(rootTarget)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: insertTarget == rootTarget ? "scope" : "arrow.turn.down.right")
                            .font(.system(size: 11, weight: .bold))
                        Text(
                            activeTab == .main
                            ? (lang == .zhHans ? "主程序入口（点此追加到末尾）" : "Main Program (Tap to append)")
                            : (lang == .zhHans ? "魔法函数 F1 定义区" : "Function F1 Body")
                        )
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        Spacer()
                    }
                    .foregroundColor(insertTarget == rootTarget ? AppTheme.blue : AppTheme.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(insertTarget == rootTarget ? AppTheme.blue.opacity(0.12) : Color.clear)
                    )
                }
                .buttonStyle(.plain)

                if currentRootBlocks.isEmpty {
                    VStack(spacing: 6) {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 22))
                            .foregroundColor(AppTheme.blue.opacity(0.55))
                        Text(lang == .zhHans ? "点击下方彩色积木拼出你的程序" : "Tap colorful blocks below to build your code")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 26)
                } else {
                    ForEach(currentRootBlocks) { block in
                        BlockRowView(
                            block: block,
                            lang: lang,
                            depth: 0,
                            insertTarget: insertTarget,
                            activeBlockId: activeBlockId,
                            onSelectTarget: onSelectTarget,
                            onDeleteBlock: onDeleteBlock,
                            onMoveBlock: onMoveBlock,
                            onAdjustRepeat: onAdjustRepeat,
                            onCycleCondition: onCycleCondition
                        )
                    }
                }
            }
            .padding(10)
        }
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppTheme.border, lineWidth: 1.5)
                )
        )
    }

    // MARK: - Live Python / Swift Code View

    private var codeCanvas: some View {
        VStack(spacing: 0) {
            HStack {
                HStack(spacing: 4) {
                    Circle().fill(Color(hex: 0xEF4444)).frame(width: 7, height: 7)
                    Circle().fill(Color(hex: 0xF59E0B)).frame(width: 7, height: 7)
                    Circle().fill(Color(hex: 0x22C55E)).frame(width: 7, height: 7)
                }
                Spacer()
                HStack(spacing: 4) {
                    ForEach(CodeDisplayLanguage.allCases) { cLang in
                        Button {
                            onChangeCodeLanguage(cLang)
                        } label: {
                            Text(cLang.title)
                                .font(.system(size: 10, weight: .heavy, design: .monospaced))
                                .foregroundColor(codeLanguage == cLang ? Color(hex: 0x0F172A) : Color(hex: 0x94A3B8))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule().fill(codeLanguage == cLang ? Color(hex: 0x38BDF8) : Color.white.opacity(0.08))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(hex: 0x1E293B))

            ScrollView([.vertical, .horizontal], showsIndicators: false) {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(emittedLines) { line in
                        let isActive = (line.blockId != nil && line.blockId == activeBlockId)
                        HStack(spacing: 8) {
                            Text(String(format: "%2d", line.lineNumber))
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundColor(isActive ? Color(hex: 0xFACC15) : Color(hex: 0x64748B))
                                .frame(width: 20, alignment: .trailing)

                            Text(line.text)
                                .font(.system(size: 12, weight: isActive ? .bold : .medium, design: .monospaced))
                                .foregroundColor(syntaxColor(for: line.text))
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(isActive ? AppTheme.codeLineHighlight : Color.clear)
                        )
                    }
                }
                .padding(8)
            }
        }
        .background(AppTheme.codeBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color(hex: 0x334155), lineWidth: 1.5)
        )
    }

    private func syntaxColor(for text: String) -> Color {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("#") || trimmed.hasPrefix("//") || trimmed.hasPrefix("pass") {
            return Color(hex: 0x64748B)
        }
        if trimmed.hasPrefix("for ") || trimmed.hasPrefix("while ") {
            return Color(hex: 0xFB923C)
        }
        if trimmed.hasPrefix("if ") || trimmed.hasPrefix("else") || trimmed.hasPrefix("} else") {
            return Color(hex: 0x4ADE80)
        }
        if trimmed.hasPrefix("def ") || trimmed.hasPrefix("func ") || trimmed.hasPrefix("run_") || trimmed.hasPrefix("runF1") {
            return Color(hex: 0xF472B6)
        }
        return Color(hex: 0x7DD3FC)
    }

    // MARK: - Block Palette

    private var paletteBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(allowedBlocks) { kind in
                    Button {
                        onAddBlock(kind)
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: kind.symbolName)
                                .font(.system(size: 14, weight: .bold))
                            Text(kind.shortTitle(lang))
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .fill(Color(hex: kind.deepHex))
                                    .offset(y: 3)
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .fill(Color(hex: kind.primaryHex))
                            }
                        )
                        .padding(.bottom, 3)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
        }
    }
}

/// Recursive Scratch-style block row with interactive nested slots, repeat stepper, sensor pill, and reorder/delete buttons.
private struct BlockRowView: View {
    let block: CodeBlock
    let lang: AppLanguage
    let depth: Int
    let insertTarget: InsertTarget
    let activeBlockId: UUID?

    let onSelectTarget: (InsertTarget) -> Void
    let onDeleteBlock: (UUID) -> Void
    let onMoveBlock: (UUID, Int) -> Void
    let onAdjustRepeat: (UUID, Int) -> Void
    let onCycleCondition: (UUID) -> Void

    private var isActive: Bool { activeBlockId == block.id }
    private var isThenTargeted: Bool { insertTarget == .containerThen(block.id) }
    private var isElseTargeted: Bool { insertTarget == .containerElse(block.id) }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            // Top pill header
            HStack(spacing: 6) {
                Image(systemName: block.kind.symbolName)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)

                Text(block.kind.blockLabel(lang))
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)

                if block.kind == .repeatTimes {
                    HStack(spacing: 4) {
                        Button { onAdjustRepeat(block.id, -1) } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 15))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .buttonStyle(.plain)

                        Text("\(block.repeatCount)×")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundColor(Color(hex: block.kind.deepHex))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.white))

                        Button { onAdjustRepeat(block.id, 1) } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 15))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .buttonStyle(.plain)
                    }
                }

                if block.kind == .ifCondition || block.kind == .ifElseCondition {
                    Button {
                        onCycleCondition(block.id)
                    } label: {
                        HStack(spacing: 3) {
                            Text(block.condition.title(lang))
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 9, weight: .bold))
                        }
                        .foregroundColor(Color(hex: block.kind.deepHex))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.white))
                    }
                    .buttonStyle(.plain)
                }

                Spacer(minLength: 4)

                // Compact Up / Down / Delete controls
                HStack(spacing: 4) {
                    Button { onMoveBlock(block.id, -1) } label: {
                        Image(systemName: "chevron.up")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(.white.opacity(0.9))
                            .padding(4)
                            .background(Circle().fill(Color.black.opacity(0.16)))
                    }
                    .buttonStyle(.plain)

                    Button { onMoveBlock(block.id, 1) } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(.white.opacity(0.9))
                            .padding(4)
                            .background(Circle().fill(Color.black.opacity(0.16)))
                    }
                    .buttonStyle(.plain)

                    Button { onDeleteBlock(block.id) } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(.white)
                            .padding(4)
                            .background(Circle().fill(Color.black.opacity(0.24)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(hex: block.kind.primaryHex))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(isActive ? Color(hex: 0xFACC15) : Color(hex: block.kind.deepHex), lineWidth: isActive ? 3 : 1.5)
                    )
            )
            .shadow(color: isActive ? Color(hex: 0xFACC15).opacity(0.55) : Color.clear, radius: 6)

            // Nested THEN container slot
            if block.kind.isContainer {
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(block.children) { child in
                        BlockRowView(
                            block: child,
                            lang: lang,
                            depth: depth + 1,
                            insertTarget: insertTarget,
                            activeBlockId: activeBlockId,
                            onSelectTarget: onSelectTarget,
                            onDeleteBlock: onDeleteBlock,
                            onMoveBlock: onMoveBlock,
                            onAdjustRepeat: onAdjustRepeat,
                            onCycleCondition: onCycleCondition
                        )
                    }

                    Button {
                        onSelectTarget(.containerThen(block.id))
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: isThenTargeted ? "plus.circle.fill" : "plus.circle")
                                .font(.system(size: 12, weight: .bold))
                            Text(
                                isThenTargeted
                                ? (lang == .zhHans ? "当前插入点：点击下方积木放入这里" : "Selected: tap blocks below to add here")
                                : (lang == .zhHans ? "点此往内部添加积木" : "Tap to insert blocks inside")
                            )
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            Spacer()
                        }
                        .foregroundColor(isThenTargeted ? Color(hex: block.kind.deepHex) : AppTheme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(isThenTargeted ? Color(hex: block.kind.primaryHex).opacity(0.14) : Color(hex: 0xF8FAFC))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(
                                            isThenTargeted ? Color(hex: block.kind.primaryHex) : Color(hex: 0xCBD5E1),
                                            style: StrokeStyle(lineWidth: 1.5, dash: [5, 3])
                                        )
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.leading, 14)
                .overlay(
                    Rectangle()
                        .fill(Color(hex: block.kind.primaryHex).opacity(0.45))
                        .frame(width: 3)
                        .padding(.leading, 4),
                    alignment: .leading
                )
            }

            // Nested ELSE slot for If/Else
            if block.kind.hasElseBranch {
                HStack(spacing: 5) {
                    Text(lang == .zhHans ? "否则 Else" : "Else")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color(hex: block.kind.deepHex)))
                    Spacer()
                }
                .padding(.leading, 6)

                VStack(alignment: .leading, spacing: 5) {
                    ForEach(block.elseChildren) { child in
                        BlockRowView(
                            block: child,
                            lang: lang,
                            depth: depth + 1,
                            insertTarget: insertTarget,
                            activeBlockId: activeBlockId,
                            onSelectTarget: onSelectTarget,
                            onDeleteBlock: onDeleteBlock,
                            onMoveBlock: onMoveBlock,
                            onAdjustRepeat: onAdjustRepeat,
                            onCycleCondition: onCycleCondition
                        )
                    }

                    Button {
                        onSelectTarget(.containerElse(block.id))
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: isElseTargeted ? "plus.circle.fill" : "plus.circle")
                                .font(.system(size: 12, weight: .bold))
                            Text(
                                isElseTargeted
                                ? (lang == .zhHans ? "当前插入点（否则分支）" : "Selected (Else branch)")
                                : (lang == .zhHans ? "点此往「否则」里加积木" : "Tap to insert into Else")
                            )
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            Spacer()
                        }
                        .foregroundColor(isElseTargeted ? Color(hex: block.kind.deepHex) : AppTheme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(isElseTargeted ? Color(hex: block.kind.primaryHex).opacity(0.14) : Color(hex: 0xF8FAFC))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(
                                            isElseTargeted ? Color(hex: block.kind.primaryHex) : Color(hex: 0xCBD5E1),
                                            style: StrokeStyle(lineWidth: 1.5, dash: [5, 3])
                                        )
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.leading, 14)
                .overlay(
                    Rectangle()
                        .fill(Color(hex: block.kind.deepHex).opacity(0.45))
                        .frame(width: 3)
                        .padding(.leading, 4),
                    alignment: .leading
                )
            }
        }
    }
}
