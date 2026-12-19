import Foundation

enum GradeLevel: Int, Codable, CaseIterable, Identifiable {
    case grade1 = 1
    case grade2 = 2
    case grade3 = 3
    case grade4 = 4
    case grade5 = 5
    case grade6 = 6

    var id: Int { rawValue }

    func title(_ lang: AppLanguage) -> String {
        switch self {
        case .grade1: return lang == .zhHans ? "一年级" : "Grade 1"
        case .grade2: return lang == .zhHans ? "二年级" : "Grade 2"
        case .grade3: return lang == .zhHans ? "三年级" : "Grade 3"
        case .grade4: return lang == .zhHans ? "四年级" : "Grade 4"
        case .grade5: return lang == .zhHans ? "五年级" : "Grade 5"
        case .grade6: return lang == .zhHans ? "六年级" : "Grade 6"
        }
    }

    func planetName(_ lang: AppLanguage) -> String {
        switch self {
        case .grade1: return lang == .zhHans ? "启蒙指令星" : "Icon Trail Planet"
        case .grade2: return lang == .zhHans ? "循环魔法星" : "Loop Magic Planet"
        case .grade3: return lang == .zhHans ? "条件判断星" : "Logic Gate Planet"
        case .grade4: return lang == .zhHans ? "函数工坊星" : "Function Forge Planet"
        case .grade5: return lang == .zhHans ? "双语代码星" : "Python Bridge Planet"
        case .grade6: return lang == .zhHans ? "AI 未来星" : "AI Future Planet"
        }
    }

    func summary(_ lang: AppLanguage) -> String {
        switch self {
        case .grade1: return lang == .zhHans ? "图标顺序 · 转向跳跃 · 找 Bug" : "Icon steps · Jump · First Bugs"
        case .grade2: return lang == .zhHans ? "重复循环 · 规律提炼 · 开关机关" : "Repeat loops · Patterns · Switches"
        case .grade3: return lang == .zhHans ? "如果/否则 · 传感器 · 传送门" : "If / Else · Sensors · Portals"
        case .grade4: return lang == .zhHans ? "自定义函数 F1 · 代码复用 · 调试" : "Custom Functions · Reuse · Debug"
        case .grade5: return lang == .zhHans ? "Python 双视图 · While · 嵌套循环" : "Python Dual-View · While · Nested"
        case .grade6: return lang == .zhHans ? "自主避障算法 · AI 训练实验室" : "Autonomous Logic · AI Mini-Lab"
        }
    }

    var symbolName: String {
        switch self {
        case .grade1: return "sparkles"
        case .grade2: return "repeat.circle.fill"
        case .grade3: return "arrow.triangle.branch"
        case .grade4: return "wand.and.stars"
        case .grade5: return "chevron.left.forwardslash.chevron.right"
        case .grade6: return "brain.head.profile"
        }
    }

    var primaryHex: UInt {
        switch self {
        case .grade1: return 0x22C55E
        case .grade2: return 0xFF8A2B
        case .grade3: return 0x2589FF
        case .grade4: return 0xEC4899
        case .grade5: return 0x8B5CF6
        case .grade6: return 0x0EA5E9
        }
    }

    var deepHex: UInt {
        switch self {
        case .grade1: return 0x159A45
        case .grade2: return 0xD6640E
        case .grade3: return 0x1562C2
        case .grade4: return 0xBE185D
        case .grade5: return 0x6736C9
        case .grade6: return 0x0379B0
        }
    }

    var softBgHex: UInt {
        switch self {
        case .grade1: return 0xEAFDF0
        case .grade2: return 0xFFF3E6
        case .grade3: return 0xEAF4FF
        case .grade4: return 0xFDF0F7
        case .grade5: return 0xF3EEFF
        case .grade6: return 0xE6F8FF
        }
    }

    var defaultsToDualCodeView: Bool {
        rawValue >= 5
    }
}

enum StageKind: String, Codable, Hashable {
    case explore
    case challenge
    case boss

    func badgeTitle(_ lang: AppLanguage) -> String {
        switch self {
        case .explore: return lang == .zhHans ? "基础探索" : "Explore"
        case .challenge: return lang == .zhHans ? "进阶挑战" : "Challenge"
        case .boss: return lang == .zhHans ? "Boss 试炼" : "Boss Trial"
        }
    }
}

struct PlanetUnit: Identifiable, Hashable {
    let id: String
    let grade: GradeLevel
    let unitIndex: Int
    let title: LText
    let subtitle: LText
    let iconName: String
    let levels: [CodingLevel]
}

struct CodingLevel: Identifiable, Hashable {
    let id: String
    let grade: GradeLevel
    let unitId: String
    let stageIndex: Int
    let stageKind: StageKind
    let title: LText
    let conceptTag: LText
    let objective: LText
    let hint: LText
    let rows: Int
    let cols: Int
    let grid: [[TileType]]
    let startPos: GridPos
    let startDir: Direction
    let allowedBlocks: [BlockKind]
    let allowFunctionTab: Bool
    let parBlocks: Int
    let starterMainBlocks: [CodeBlock]
    let starterFunctionBlocks: [CodeBlock]
    let isDebugLevel: Bool
    let isDailyChallenge: Bool
    let opensAILab: Bool

    var totalGems: Int {
        grid.flatMap { $0 }.filter { $0 == .gem }.count
    }

    var goalPos: GridPos? {
        for r in 0..<rows {
            for c in 0..<cols where grid[r][c] == .goal {
                return GridPos(row: r, col: c)
            }
        }
        return nil
    }
}

enum CodeSessionMode: Identifiable, Equatable {
    case level(CodingLevel)
    case daily(CodingLevel, dateKey: String)
    case debug(CodingLevel)

    var id: String {
        switch self {
        case .level(let lvl): return "level_\(lvl.id)"
        case .daily(let lvl, let dateKey): return "daily_\(dateKey)_\(lvl.id)"
        case .debug(let lvl): return "debug_\(lvl.id)"
        }
    }

    var level: CodingLevel {
        switch self {
        case .level(let lvl), .daily(let lvl, _), .debug(let lvl):
            return lvl
        }
    }
}

// MARK: - AI Mini-Lab Models

struct AISampleItem: Identifiable, Hashable {
    let id: String
    let emoji: String
    let name: LText
    let featureX: Double // 0.0 ... 1.0 (e.g., Soft/Organic -> Hard/Metal)
    let featureY: Double // 0.0 ... 1.0 (e.g., Cool/Light -> Warm/Heavy)
    let trueClass: Int   // 0 or 1
}

struct AILabScenario: Identifiable, Hashable {
    let id: String
    let title: LText
    let subtitle: LText
    let class0Name: LText
    let class1Name: LText
    let class0ColorHex: UInt
    let class1ColorHex: UInt
    let axisXLabel: LText
    let axisYLabel: LText
    let trainingPool: [AISampleItem]
    let testSet: [AISampleItem]
}

// MARK: - CS Concept Sprint Quiz Models

struct ConceptQuizQuestion: Identifiable, Hashable {
    let id: String
    let tag: LText
    let prompt: LText
    let options: [LText]
    let correctIndex: Int
    let explanation: LText
}
