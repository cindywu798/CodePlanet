import Foundation

enum Direction: Int, Codable, CaseIterable, Hashable {
    case up = 0
    case right = 1
    case down = 2
    case left = 3

    var dRow: Int {
        switch self {
        case .up: return -1
        case .right: return 0
        case .down: return 1
        case .left: return 0
        }
    }

    var dCol: Int {
        switch self {
        case .up: return 0
        case .right: return 1
        case .down: return 0
        case .left: return -1
        }
    }

    var turnedRight: Direction {
        Direction(rawValue: (rawValue + 1) % 4) ?? .right
    }

    var turnedLeft: Direction {
        Direction(rawValue: (rawValue + 3) % 4) ?? .left
    }

    var angleDegrees: Double {
        switch self {
        case .up: return -90
        case .right: return 0
        case .down: return 90
        case .left: return 180
        }
    }

    var symbolName: String {
        switch self {
        case .up: return "arrow.up"
        case .right: return "arrow.right"
        case .down: return "arrow.down"
        case .left: return "arrow.left"
        }
    }

    func label(_ lang: AppLanguage) -> String {
        switch self {
        case .up: return lang == .zhHans ? "向上" : "Up"
        case .right: return lang == .zhHans ? "向右" : "Right"
        case .down: return lang == .zhHans ? "向下" : "Down"
        case .left: return lang == .zhHans ? "向左" : "Left"
        }
    }
}

struct GridPos: Codable, Hashable, Equatable {
    var row: Int
    var col: Int

    func moved(_ dir: Direction, steps: Int = 1) -> GridPos {
        GridPos(row: row + dir.dRow * steps, col: col + dir.dCol * steps)
    }
}

enum TileType: String, Codable, CaseIterable, Hashable {
    case empty
    case wall
    case water
    case gem
    case switchTile
    case gate
    case portal
    case goal

    var symbolName: String {
        switch self {
        case .empty: return "square.grid.2x2"
        case .wall: return "mountain.2.fill"
        case .water: return "water.waves"
        case .gem: return "sparkles"
        case .switchTile: return "switch.2"
        case .gate: return "lock.shield.fill"
        case .portal: return "hurricane"
        case .goal: return "flag.checkered"
        }
    }

    func title(_ lang: AppLanguage) -> String {
        switch self {
        case .empty: return lang == .zhHans ? "星砖" : "Floor"
        case .wall: return lang == .zhHans ? "陨石" : "Wall"
        case .water: return lang == .zhHans ? "小河" : "Water"
        case .gem: return lang == .zhHans ? "星晶" : "Gem"
        case .switchTile: return lang == .zhHans ? "开关" : "Switch"
        case .gate: return lang == .zhHans ? "激光门" : "Gate"
        case .portal: return lang == .zhHans ? "传送门" : "Portal"
        case .goal: return lang == .zhHans ? "终点" : "Goal"
        }
    }
}

enum SensorCondition: String, Codable, CaseIterable, Hashable, Identifiable {
    case wallAhead
    case waterAhead
    case onSwitch
    case gemAhead
    case pathClear

    var id: String { rawValue }

    func title(_ lang: AppLanguage) -> String {
        switch self {
        case .wallAhead: return lang == .zhHans ? "前方有障碍" : "Wall Ahead"
        case .waterAhead: return lang == .zhHans ? "前方有小河" : "Water Ahead"
        case .onSwitch: return lang == .zhHans ? "脚下有开关" : "On Switch"
        case .gemAhead: return lang == .zhHans ? "前方有星晶" : "Gem Ahead"
        case .pathClear: return lang == .zhHans ? "前方畅通" : "Path Clear"
        }
    }

    var pythonExpr: String {
        switch self {
        case .wallAhead: return "is_wall_ahead()"
        case .waterAhead: return "is_water_ahead()"
        case .onSwitch: return "is_on_switch()"
        case .gemAhead: return "is_gem_ahead()"
        case .pathClear: return "is_path_clear()"
        }
    }

    var swiftExpr: String {
        switch self {
        case .wallAhead: return "isWallAhead()"
        case .waterAhead: return "isWaterAhead()"
        case .onSwitch: return "isOnSwitch()"
        case .gemAhead: return "isGemAhead()"
        case .pathClear: return "isPathClear()"
        }
    }

    var nextCase: SensorCondition {
        let all = Self.allCases
        guard let idx = all.firstIndex(of: self) else { return .wallAhead }
        return all[(idx + 1) % all.count]
    }
}

enum BlockKind: String, Codable, CaseIterable, Hashable, Identifiable {
    case moveForward
    case turnLeft
    case turnRight
    case jump
    case toggleSwitch
    case repeatTimes
    case whileNotGoal
    case ifCondition
    case ifElseCondition
    case callFunction

    var id: String { rawValue }

    var isContainer: Bool {
        switch self {
        case .repeatTimes, .whileNotGoal, .ifCondition, .ifElseCondition:
            return true
        default:
            return false
        }
    }

    var hasElseBranch: Bool {
        self == .ifElseCondition
    }

    var symbolName: String {
        switch self {
        case .moveForward: return "arrow.up.circle.fill"
        case .turnLeft: return "arrow.turn.up.left"
        case .turnRight: return "arrow.turn.up.right"
        case .jump: return "figure.jumprope"
        case .toggleSwitch: return "power.circle.fill"
        case .repeatTimes: return "repeat.circle.fill"
        case .whileNotGoal: return "infinity.circle.fill"
        case .ifCondition: return "arrow.triangle.branch"
        case .ifElseCondition: return "point.3.connected.trianglepath.dotted"
        case .callFunction: return "wand.and.stars"
        }
    }

    var primaryHex: UInt {
        switch self {
        case .moveForward: return 0x2589FF
        case .turnLeft, .turnRight: return 0x0EA5E9
        case .jump: return 0x14B8A6
        case .toggleSwitch: return 0xF59E0B
        case .repeatTimes: return 0xFF7A2F
        case .whileNotGoal: return 0x8B5CF6
        case .ifCondition, .ifElseCondition: return 0x22C55E
        case .callFunction: return 0xEC4899
        }
    }

    var deepHex: UInt {
        switch self {
        case .moveForward: return 0x1664C8
        case .turnLeft, .turnRight: return 0x0379B0
        case .jump: return 0x0D8A7B
        case .toggleSwitch: return 0xC97A06
        case .repeatTimes: return 0xD45A12
        case .whileNotGoal: return 0x6D3CD6
        case .ifCondition, .ifElseCondition: return 0x169947
        case .callFunction: return 0xBE185D
        }
    }

    func shortTitle(_ lang: AppLanguage) -> String {
        switch self {
        case .moveForward: return lang == .zhHans ? "前进" : "Move"
        case .turnLeft: return lang == .zhHans ? "左转" : "Left"
        case .turnRight: return lang == .zhHans ? "右转" : "Right"
        case .jump: return lang == .zhHans ? "跳跃" : "Jump"
        case .toggleSwitch: return lang == .zhHans ? "开关" : "Toggle"
        case .repeatTimes: return lang == .zhHans ? "重复" : "Repeat"
        case .whileNotGoal: return lang == .zhHans ? "直到终点" : "While"
        case .ifCondition: return lang == .zhHans ? "如果" : "If"
        case .ifElseCondition: return lang == .zhHans ? "如果/否则" : "If/Else"
        case .callFunction: return lang == .zhHans ? "调用 F1" : "Call F1"
        }
    }

    func blockLabel(_ lang: AppLanguage) -> String {
        switch self {
        case .moveForward: return lang == .zhHans ? "向前走 1 步" : "Move Forward"
        case .turnLeft: return lang == .zhHans ? "向左转 90°" : "Turn Left"
        case .turnRight: return lang == .zhHans ? "向右转 90°" : "Turn Right"
        case .jump: return lang == .zhHans ? "向前跳 2 格" : "Jump Over"
        case .toggleSwitch: return lang == .zhHans ? "切换机关开关" : "Toggle Switch"
        case .repeatTimes: return lang == .zhHans ? "重复执行" : "Repeat"
        case .whileNotGoal: return lang == .zhHans ? "循环直到终点" : "While Not Goal"
        case .ifCondition: return lang == .zhHans ? "如果" : "If"
        case .ifElseCondition: return lang == .zhHans ? "如果" : "If"
        case .callFunction: return lang == .zhHans ? "运行魔法函数 F1" : "Call Function F1"
        }
    }
}

struct CodeBlock: Identifiable, Codable, Hashable {
    var id: UUID
    var kind: BlockKind
    var repeatCount: Int
    var condition: SensorCondition
    var children: [CodeBlock]
    var elseChildren: [CodeBlock]

    init(
        id: UUID = UUID(),
        kind: BlockKind,
        repeatCount: Int = 3,
        condition: SensorCondition = .wallAhead,
        children: [CodeBlock] = [],
        elseChildren: [CodeBlock] = []
    ) {
        self.id = id
        self.kind = kind
        self.repeatCount = repeatCount
        self.condition = condition
        self.children = children
        self.elseChildren = elseChildren
    }

    var recursiveCount: Int {
        1 + children.reduce(0) { $0 + $1.recursiveCount } + elseChildren.reduce(0) { $0 + $1.recursiveCount }
    }
}

enum InsertTarget: Equatable {
    case mainRoot
    case functionRoot
    case containerThen(UUID)
    case containerElse(UUID)
}

struct ProgramWorkspace: Codable, Equatable {
    var mainBlocks: [CodeBlock]
    var functionBlocks: [CodeBlock]

    init(mainBlocks: [CodeBlock] = [], functionBlocks: [CodeBlock] = []) {
        self.mainBlocks = mainBlocks
        self.functionBlocks = functionBlocks
    }

    var totalBlockCount: Int {
        mainBlocks.reduce(0) { $0 + $1.recursiveCount } +
        functionBlocks.reduce(0) { $0 + $1.recursiveCount }
    }

    var isEmpty: Bool {
        mainBlocks.isEmpty && functionBlocks.isEmpty
    }

    mutating func append(_ block: CodeBlock, to target: InsertTarget) {
        switch target {
        case .mainRoot:
            mainBlocks.append(block)
        case .functionRoot:
            functionBlocks.append(block)
        case .containerThen(let containerID):
            if !Self.insertInTree(&mainBlocks, containerID: containerID, block: block, intoElse: false) {
                if !Self.insertInTree(&functionBlocks, containerID: containerID, block: block, intoElse: false) {
                    mainBlocks.append(block)
                }
            }
        case .containerElse(let containerID):
            if !Self.insertInTree(&mainBlocks, containerID: containerID, block: block, intoElse: true) {
                if !Self.insertInTree(&functionBlocks, containerID: containerID, block: block, intoElse: true) {
                    mainBlocks.append(block)
                }
            }
        }
    }

    mutating func delete(blockID: UUID) {
        _ = Self.deleteInTree(&mainBlocks, blockID: blockID)
        _ = Self.deleteInTree(&functionBlocks, blockID: blockID)
    }

    mutating func move(blockID: UUID, offset: Int) {
        if !Self.moveInTree(&mainBlocks, blockID: blockID, offset: offset) {
            _ = Self.moveInTree(&functionBlocks, blockID: blockID, offset: offset)
        }
    }

    mutating func updateRepeatCount(blockID: UUID, delta: Int) {
        if !Self.updateInTree(&mainBlocks, blockID: blockID, transform: { block in
            block.repeatCount = min(8, max(2, block.repeatCount + delta))
        }) {
            _ = Self.updateInTree(&functionBlocks, blockID: blockID, transform: { block in
                block.repeatCount = min(8, max(2, block.repeatCount + delta))
            })
        }
    }

    mutating func cycleCondition(blockID: UUID) {
        if !Self.updateInTree(&mainBlocks, blockID: blockID, transform: { block in
            block.condition = block.condition.nextCase
        }) {
            _ = Self.updateInTree(&functionBlocks, blockID: blockID, transform: { block in
                block.condition = block.condition.nextCase
            })
        }
    }

    func contains(blockID: UUID) -> Bool {
        Self.containsInTree(mainBlocks, blockID: blockID) || Self.containsInTree(functionBlocks, blockID: blockID)
    }

    private static func insertInTree(_ list: inout [CodeBlock], containerID: UUID, block: CodeBlock, intoElse: Bool) -> Bool {
        for idx in list.indices {
            if list[idx].id == containerID {
                if intoElse {
                    list[idx].elseChildren.append(block)
                } else {
                    list[idx].children.append(block)
                }
                return true
            }
            if insertInTree(&list[idx].children, containerID: containerID, block: block, intoElse: intoElse) {
                return true
            }
            if insertInTree(&list[idx].elseChildren, containerID: containerID, block: block, intoElse: intoElse) {
                return true
            }
        }
        return false
    }

    private static func deleteInTree(_ list: inout [CodeBlock], blockID: UUID) -> Bool {
        if let idx = list.firstIndex(where: { $0.id == blockID }) {
            list.remove(at: idx)
            return true
        }
        for idx in list.indices {
            if deleteInTree(&list[idx].children, blockID: blockID) { return true }
            if deleteInTree(&list[idx].elseChildren, blockID: blockID) { return true }
        }
        return false
    }

    private static func moveInTree(_ list: inout [CodeBlock], blockID: UUID, offset: Int) -> Bool {
        if let idx = list.firstIndex(where: { $0.id == blockID }) {
            let target = idx + offset
            guard target >= 0 && target < list.count else { return true }
            list.swapAt(idx, target)
            return true
        }
        for idx in list.indices {
            if moveInTree(&list[idx].children, blockID: blockID, offset: offset) { return true }
            if moveInTree(&list[idx].elseChildren, blockID: blockID, offset: offset) { return true }
        }
        return false
    }

    private static func updateInTree(_ list: inout [CodeBlock], blockID: UUID, transform: (inout CodeBlock) -> Void) -> Bool {
        for idx in list.indices {
            if list[idx].id == blockID {
                transform(&list[idx])
                return true
            }
            if updateInTree(&list[idx].children, blockID: blockID, transform: transform) { return true }
            if updateInTree(&list[idx].elseChildren, blockID: blockID, transform: transform) { return true }
        }
        return false
    }

    private static func containsInTree(_ list: [CodeBlock], blockID: UUID) -> Bool {
        for item in list {
            if item.id == blockID { return true }
            if containsInTree(item.children, blockID: blockID) { return true }
            if containsInTree(item.elseChildren, blockID: blockID) { return true }
        }
        return false
    }
}
