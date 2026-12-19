import Foundation

enum CodeDisplayLanguage: String, Codable, CaseIterable, Identifiable {
    case python
    case swift

    var id: String { rawValue }

    var title: String {
        switch self {
        case .python: return "Python"
        case .swift: return "Swift"
        }
    }
}

struct EmittedCodeLine: Identifiable, Hashable {
    let id: Int
    let lineNumber: Int
    let text: String
    let blockId: UUID?
    let indent: Int
}

enum StepEvent: Equatable {
    case start
    case moved
    case turned
    case jumped
    case collectedGem
    case toggledSwitch
    case teleported
    case bumpedWall
    case fellInWater
    case hitLockedGate
    case outOfBounds
    case nothingToToggle
    case infiniteLoop
    case victory
    case incomplete
}

enum ExecutionOutcome: Equatable {
    case victory
    case failed(StepEvent)
    case incomplete
}

struct ExecutionStep: Identifiable, Equatable {
    let id: Int
    let activeBlockId: UUID?
    let pos: GridPos
    let dir: Direction
    let collectedGems: Set<GridPos>
    let toggledSwitches: Set<GridPos>
    let gatesOpen: Bool
    let trail: [GridPos]
    let event: StepEvent
    let message: LText
}

struct ExecutionResult: Equatable {
    let steps: [ExecutionStep]
    let outcome: ExecutionOutcome
    let finalMessage: LText
    let actionCount: Int
}

/// Deterministic AST execution engine and real-time Python/Swift code emitter.
enum CodeInterpreter {
    static let maxActions = 120
    static let maxCallDepth = 8

    // MARK: - Execution

    static func run(
        grid: [[TileType]],
        rows: Int,
        cols: Int,
        startPos: GridPos,
        startDir: Direction,
        workspace: ProgramWorkspace
    ) -> ExecutionResult {
        var totalGems = 0
        var goalPos: GridPos? = nil
        var portals: [GridPos] = []

        for r in 0..<rows {
            for c in 0..<cols {
                switch grid[r][c] {
                case .gem:
                    totalGems += 1
                case .goal:
                    goalPos = GridPos(row: r, col: c)
                case .portal:
                    portals.append(GridPos(row: r, col: c))
                default:
                    break
                }
            }
        }

        var pos = startPos
        var dir = startDir
        var collectedGems: Set<GridPos> = []
        var toggledSwitches: Set<GridPos> = []
        var gatesOpen = false
        var trail: [GridPos] = [startPos]
        var steps: [ExecutionStep] = [
            ExecutionStep(
                id: 0,
                activeBlockId: nil,
                pos: pos,
                dir: dir,
                collectedGems: collectedGems,
                toggledSwitches: toggledSwitches,
                gatesOpen: gatesOpen,
                trail: trail,
                event: .start,
                message: LText(zh: "比特准备出发！", en: "Bit is ready to roll!")
            )
        ]

        var actionCount = 0
        var outcome: ExecutionOutcome? = nil
        var finalMessage = LText(zh: "", en: "")

        func inBounds(_ p: GridPos) -> Bool {
            p.row >= 0 && p.row < rows && p.col >= 0 && p.col < cols
        }

        func isWalkable(_ p: GridPos) -> Bool {
            guard inBounds(p) else { return false }
            let tile = grid[p.row][p.col]
            if tile == .wall || tile == .water { return false }
            if tile == .gate && !gatesOpen { return false }
            return true
        }

        func hasWon() -> Bool {
            if let goal = goalPos {
                return pos == goal && collectedGems.count == totalGems
            }
            return totalGems > 0 && collectedGems.count == totalGems
        }

        func appendStep(blockId: UUID?, event: StepEvent, message: LText) {
            steps.append(
                ExecutionStep(
                    id: steps.count,
                    activeBlockId: blockId,
                    pos: pos,
                    dir: dir,
                    collectedGems: collectedGems,
                    toggledSwitches: toggledSwitches,
                    gatesOpen: gatesOpen,
                    trail: trail,
                    event: event,
                    message: message
                )
            )
        }

        func evaluate(_ cond: SensorCondition) -> Bool {
            let ahead = pos.moved(dir, steps: 1)
            switch cond {
            case .wallAhead:
                if !inBounds(ahead) { return true }
                let tile = grid[ahead.row][ahead.col]
                return tile == .wall || (tile == .gate && !gatesOpen)
            case .waterAhead:
                guard inBounds(ahead) else { return false }
                return grid[ahead.row][ahead.col] == .water
            case .onSwitch:
                guard inBounds(pos) else { return false }
                return grid[pos.row][pos.col] == .switchTile && !toggledSwitches.contains(pos)
            case .gemAhead:
                guard inBounds(ahead) else { return false }
                return grid[ahead.row][ahead.col] == .gem && !collectedGems.contains(ahead)
            case .pathClear:
                return isWalkable(ahead)
            }
        }

        func handleLanding(blockId: UUID, baseEvent: StepEvent, baseMessage: LText) {
            var event = baseEvent
            var msg = baseMessage

            if grid[pos.row][pos.col] == .gem && !collectedGems.contains(pos) {
                collectedGems.insert(pos)
                event = .collectedGem
                msg = LText(
                    zh: "太棒了！收集到星晶 (\(collectedGems.count)/\(totalGems))",
                    en: "Awesome! Collected gem (\(collectedGems.count)/\(totalGems))"
                )
            }

            if grid[pos.row][pos.col] == .portal,
               let other = portals.first(where: { $0 != pos }) {
                appendStep(blockId: blockId, event: event, message: msg)
                pos = other
                trail.append(other)
                event = .teleported
                msg = LText(zh: "咻！量子传送门跃迁成功！", en: "Whoosh! Warped through the portal!")
            }

            if hasWon() {
                outcome = .victory
                finalMessage = LText(zh: "任务完成！比特太厉害了！", en: "Mission complete! Way to go, Bit!")
                appendStep(blockId: blockId, event: .victory, message: finalMessage)
            } else {
                appendStep(blockId: blockId, event: event, message: msg)
            }
        }

        func executeBlock(_ block: CodeBlock, depth: Int) {
            guard outcome == nil else { return }
            if actionCount >= maxActions {
                outcome = .failed(.infiniteLoop)
                finalMessage = LText(
                    zh: "步数太多啦（超过 120 步），是不是陷入无限循环了？检查一下循环条件吧！",
                    en: "Too many steps (over 120)! Could there be an infinite loop? Check your loop!"
                )
                appendStep(blockId: block.id, event: .infiniteLoop, message: finalMessage)
                return
            }

            switch block.kind {
            case .moveForward:
                actionCount += 1
                let next = pos.moved(dir, steps: 1)
                if !inBounds(next) {
                    outcome = .failed(.outOfBounds)
                    finalMessage = LText(zh: "哎呀！快走出星球边界了，试试在前面加一个转向吧！", en: "Whoa! Edge of the planet ahead. Try turning first!")
                    appendStep(blockId: block.id, event: .outOfBounds, message: finalMessage)
                    return
                }
                let tile = grid[next.row][next.col]
                if tile == .wall {
                    outcome = .failed(.bumpedWall)
                    finalMessage = LText(zh: "砰！前面是陨石墙，需要转弯绕开它哦！", en: "Bonk! A meteor wall blocks the way. Try turning around it!")
                    appendStep(blockId: block.id, event: .bumpedWall, message: finalMessage)
                    return
                }
                if tile == .water {
                    outcome = .failed(.fellInWater)
                    finalMessage = LText(zh: "扑通！前面是能量小河，试试用「跳跃」积木跨过去吧！", en: "Splash! Water ahead. Use the Jump block to leap over it!")
                    appendStep(blockId: block.id, event: .fellInWater, message: finalMessage)
                    return
                }
                if tile == .gate && !gatesOpen {
                    outcome = .failed(.hitLockedGate)
                    finalMessage = LText(zh: "激光门还没打开！先去踩一下机关开关并使用「切换开关」吧！", en: "Laser gate is locked! Step on a switch and use Toggle Switch first!")
                    appendStep(blockId: block.id, event: .hitLockedGate, message: finalMessage)
                    return
                }
                pos = next
                trail.append(pos)
                handleLanding(
                    blockId: block.id,
                    baseEvent: .moved,
                    baseMessage: LText(zh: "比特向前走了一步", en: "Bit moved forward 1 step")
                )

            case .turnLeft:
                actionCount += 1
                dir = dir.turnedLeft
                appendStep(
                    blockId: block.id,
                    event: .turned,
                    message: LText(zh: "向左转，现在面向\(dir.label(.zhHans))", en: "Turned left, now facing \(dir.label(.en))")
                )

            case .turnRight:
                actionCount += 1
                dir = dir.turnedRight
                appendStep(
                    blockId: block.id,
                    event: .turned,
                    message: LText(zh: "向右转，现在面向\(dir.label(.zhHans))", en: "Turned right, now facing \(dir.label(.en))")
                )

            case .jump:
                actionCount += 1
                let mid = pos.moved(dir, steps: 1)
                let land = pos.moved(dir, steps: 2)
                if !inBounds(mid) || !inBounds(land) {
                    outcome = .failed(.outOfBounds)
                    finalMessage = LText(zh: "跳太远啦，会落到星球外面！", en: "Jump would land outside the planet!")
                    appendStep(blockId: block.id, event: .outOfBounds, message: finalMessage)
                    return
                }
                let midTile = grid[mid.row][mid.col]
                if midTile == .wall {
                    outcome = .failed(.bumpedWall)
                    finalMessage = LText(zh: "陨石墙太高了跳不过去，只能跳过小河哦！", en: "Meteor walls are too tall to jump over—Jump works over water!")
                    appendStep(blockId: block.id, event: .bumpedWall, message: finalMessage)
                    return
                }
                if midTile == .gate && !gatesOpen {
                    outcome = .failed(.hitLockedGate)
                    finalMessage = LText(zh: "激光门太高啦，必须先打开开关！", en: "Laser gate is too high—open it with a switch first!")
                    appendStep(blockId: block.id, event: .hitLockedGate, message: finalMessage)
                    return
                }
                let landTile = grid[land.row][land.col]
                if landTile == .wall {
                    outcome = .failed(.bumpedWall)
                    finalMessage = LText(zh: "落脚点是陨石墙，撞到啦！", en: "Landing spot is a meteor wall!")
                    appendStep(blockId: block.id, event: .bumpedWall, message: finalMessage)
                    return
                }
                if landTile == .water {
                    outcome = .failed(.fellInWater)
                    finalMessage = LText(zh: "落脚点还是小河，扑通掉进水里啦！", en: "Landing tile is still water! Splash!")
                    appendStep(blockId: block.id, event: .fellInWater, message: finalMessage)
                    return
                }
                if landTile == .gate && !gatesOpen {
                    outcome = .failed(.hitLockedGate)
                    finalMessage = LText(zh: "落脚点被激光门挡住了！", en: "Landing tile is blocked by a locked gate!")
                    appendStep(blockId: block.id, event: .hitLockedGate, message: finalMessage)
                    return
                }
                pos = land
                trail.append(pos)
                handleLanding(
                    blockId: block.id,
                    baseEvent: .jumped,
                    baseMessage: LText(zh: "咻！轻盈跳过 2 格！", en: "Boing! Leapt 2 tiles forward!")
                )

            case .toggleSwitch:
                actionCount += 1
                if inBounds(pos) && grid[pos.row][pos.col] == .switchTile {
                    toggledSwitches.insert(pos)
                    gatesOpen = true
                    appendStep(
                        blockId: block.id,
                        event: .toggledSwitch,
                        message: LText(zh: "咔哒！机关启动，激光门已打开！", en: "Click! Switch activated—laser gates are open!")
                    )
                } else {
                    appendStep(
                        blockId: block.id,
                        event: .nothingToToggle,
                        message: LText(zh: "脚下没有开关，继续执行下一步", en: "No switch here, continuing...")
                    )
                }

            case .repeatTimes:
                let count = max(1, min(8, block.repeatCount))
                for _ in 0..<count {
                    guard outcome == nil else { break }
                    for child in block.children {
                        executeBlock(child, depth: depth)
                        if outcome != nil { break }
                    }
                }

            case .whileNotGoal:
                if block.children.isEmpty {
                    outcome = .failed(.infiniteLoop)
                    finalMessage = LText(zh: "「直到终点」循环里还是空的，先往里面放积木吧！", en: "The While loop is empty! Put some blocks inside it.")
                    appendStep(blockId: block.id, event: .infiniteLoop, message: finalMessage)
                    return
                }
                var loopGuard = 0
                while !hasWon() && outcome == nil {
                    loopGuard += 1
                    if loopGuard > 60 || actionCount >= maxActions {
                        outcome = .failed(.infiniteLoop)
                        finalMessage = LText(
                            zh: "循环停不下来啦！检查一下机器人是不是在原地打转？",
                            en: "The While loop didn't reach the goal! Check if Bit is going in circles."
                        )
                        appendStep(blockId: block.id, event: .infiniteLoop, message: finalMessage)
                        return
                    }
                    let beforeActions = actionCount
                    for child in block.children {
                        executeBlock(child, depth: depth)
                        if outcome != nil { break }
                    }
                    if actionCount == beforeActions && outcome == nil {
                        outcome = .failed(.infiniteLoop)
                        finalMessage = LText(
                            zh: "循环体没有执行任何动作，检查一下条件分支吧！",
                            en: "Loop body ran zero actions—check your If condition!"
                        )
                        appendStep(blockId: block.id, event: .infiniteLoop, message: finalMessage)
                        return
                    }
                }

            case .ifCondition:
                if evaluate(block.condition) {
                    for child in block.children {
                        executeBlock(child, depth: depth)
                        if outcome != nil { break }
                    }
                }

            case .ifElseCondition:
                let branch = evaluate(block.condition) ? block.children : block.elseChildren
                for child in branch {
                    executeBlock(child, depth: depth)
                    if outcome != nil { break }
                }

            case .callFunction:
                if depth >= maxCallDepth {
                    outcome = .failed(.infiniteLoop)
                    finalMessage = LText(
                        zh: "函数 F1 自己调用自己太多次啦（递归超限）！",
                        en: "Function F1 called itself too many times (recursion limit)!"
                    )
                    appendStep(blockId: block.id, event: .infiniteLoop, message: finalMessage)
                    return
                }
                for child in workspace.functionBlocks {
                    executeBlock(child, depth: depth + 1)
                    if outcome != nil { break }
                }
            }
        }

        for block in workspace.mainBlocks {
            executeBlock(block, depth: 0)
            if outcome != nil { break }
        }

        if outcome == nil {
            if hasWon() {
                outcome = .victory
                finalMessage = LText(zh: "任务完成！比特太厉害了！", en: "Mission complete! Way to go, Bit!")
                appendStep(blockId: nil, event: .victory, message: finalMessage)
            } else {
                outcome = .incomplete
                let missingGems = max(0, totalGems - collectedGems.count)
                if missingGems > 0 {
                    finalMessage = LText(
                        zh: "程序跑完啦，但还有 \(missingGems) 颗星晶没收集到哦！",
                        en: "Program finished, but \(missingGems) gem(s) still need to be collected!"
                    )
                } else {
                    finalMessage = LText(
                        zh: "就差一点点！再加几块积木让比特到达终点旗帜吧！",
                        en: "So close! Add a few more blocks to guide Bit to the goal flag!"
                    )
                }
                appendStep(blockId: nil, event: .incomplete, message: finalMessage)
            }
        }

        return ExecutionResult(
            steps: steps,
            outcome: outcome ?? .incomplete,
            finalMessage: finalMessage,
            actionCount: actionCount
        )
    }

    // MARK: - Live Code Generation (Python & Swift)

    static func emitCode(
        workspace: ProgramWorkspace,
        language: CodeDisplayLanguage,
        includeFunctionHeader: Bool
    ) -> [EmittedCodeLine] {
        var lines: [EmittedCodeLine] = []

        func push(_ text: String, blockId: UUID?, indent: Int) {
            let num = lines.count + 1
            let pad = String(repeating: "    ", count: indent)
            lines.append(EmittedCodeLine(id: num, lineNumber: num, text: pad + text, blockId: blockId, indent: indent))
        }

        func emitBlocks(_ blocks: [CodeBlock], indent: Int) {
            if blocks.isEmpty {
                switch language {
                case .python:
                    push("pass  # ...", blockId: nil, indent: indent)
                case .swift:
                    push("// ...", blockId: nil, indent: indent)
                }
                return
            }
            for block in blocks {
                switch block.kind {
                case .moveForward:
                    push(language == .python ? "bit.move_forward()" : "bit.moveForward()", blockId: block.id, indent: indent)
                case .turnLeft:
                    push(language == .python ? "bit.turn_left()" : "bit.turnLeft()", blockId: block.id, indent: indent)
                case .turnRight:
                    push(language == .python ? "bit.turn_right()" : "bit.turnRight()", blockId: block.id, indent: indent)
                case .jump:
                    push("bit.jump()", blockId: block.id, indent: indent)
                case .toggleSwitch:
                    push(language == .python ? "bit.toggle_switch()" : "bit.toggleSwitch()", blockId: block.id, indent: indent)
                case .callFunction:
                    push(language == .python ? "run_f1()" : "runF1()", blockId: block.id, indent: indent)
                case .repeatTimes:
                    if language == .python {
                        push("for i in range(\(block.repeatCount)):", blockId: block.id, indent: indent)
                        emitBlocks(block.children, indent: indent + 1)
                    } else {
                        push("for _ in 0..<\(block.repeatCount) {", blockId: block.id, indent: indent)
                        emitBlocks(block.children, indent: indent + 1)
                        push("}", blockId: block.id, indent: indent)
                    }
                case .whileNotGoal:
                    if language == .python {
                        push("while not bit.at_goal():", blockId: block.id, indent: indent)
                        emitBlocks(block.children, indent: indent + 1)
                    } else {
                        push("while !bit.atGoal() {", blockId: block.id, indent: indent)
                        emitBlocks(block.children, indent: indent + 1)
                        push("}", blockId: block.id, indent: indent)
                    }
                case .ifCondition:
                    if language == .python {
                        push("if bit.\(block.condition.pythonExpr):", blockId: block.id, indent: indent)
                        emitBlocks(block.children, indent: indent + 1)
                    } else {
                        push("if bit.\(block.condition.swiftExpr) {", blockId: block.id, indent: indent)
                        emitBlocks(block.children, indent: indent + 1)
                        push("}", blockId: block.id, indent: indent)
                    }
                case .ifElseCondition:
                    if language == .python {
                        push("if bit.\(block.condition.pythonExpr):", blockId: block.id, indent: indent)
                        emitBlocks(block.children, indent: indent + 1)
                        push("else:", blockId: block.id, indent: indent)
                        emitBlocks(block.elseChildren, indent: indent + 1)
                    } else {
                        push("if bit.\(block.condition.swiftExpr) {", blockId: block.id, indent: indent)
                        emitBlocks(block.children, indent: indent + 1)
                        push("} else {", blockId: block.id, indent: indent)
                        emitBlocks(block.elseChildren, indent: indent + 1)
                        push("}", blockId: block.id, indent: indent)
                    }
                }
            }
        }

        if includeFunctionHeader || !workspace.functionBlocks.isEmpty {
            if language == .python {
                push("def run_f1():", blockId: nil, indent: 0)
                emitBlocks(workspace.functionBlocks, indent: 1)
                push("", blockId: nil, indent: 0)
            } else {
                push("func runF1() {", blockId: nil, indent: 0)
                emitBlocks(workspace.functionBlocks, indent: 1)
                push("}", blockId: nil, indent: 0)
                push("", blockId: nil, indent: 0)
            }
        }

        if workspace.mainBlocks.isEmpty {
            push(language == .python ? "# Tap blocks below to write code" : "// Tap blocks below to write code", blockId: nil, indent: 0)
        } else {
            emitBlocks(workspace.mainBlocks, indent: 0)
        }

        return lines
    }

    static func plainSourceText(
        workspace: ProgramWorkspace,
        language: CodeDisplayLanguage,
        includeFunctionHeader: Bool
    ) -> String {
        emitCode(workspace: workspace, language: language, includeFunctionHeader: includeFunctionHeader)
            .map { $0.text }
            .joined(separator: "\n")
    }
}
