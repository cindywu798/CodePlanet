import Foundation

enum RobotStage: Int, Codable, CaseIterable, Identifiable {
    case cardboard = 0
    case blockBot = 1
    case chipPilot = 2
    case quantumArchitect = 3
    case galaxyKing = 4

    var id: Int { rawValue }

    var minXP: Int {
        switch self {
        case .cardboard: return 0
        case .blockBot: return 120
        case .chipPilot: return 320
        case .quantumArchitect: return 650
        case .galaxyKing: return 1100
        }
    }

    func title(_ lang: AppLanguage) -> String {
        switch self {
        case .cardboard: return lang == .zhHans ? "纸盒小比特" : "Cardboard Bit"
        case .blockBot: return lang == .zhHans ? "积木小机甲" : "Block Bot"
        case .chipPilot: return lang == .zhHans ? "芯片领航员" : "Chip Pilot"
        case .quantumArchitect: return lang == .zhHans ? "量子架构师" : "Quantum Architect"
        case .galaxyKing: return lang == .zhHans ? "银河算法王" : "Galaxy Algo King"
        }
    }

    static func stage(for xp: Int) -> RobotStage {
        for s in Self.allCases.reversed() {
            if xp >= s.minXP { return s }
        }
        return .cardboard
    }
}

enum RobotAccessorySlot: String, Codable {
    case head
    case neck
}

enum RobotAccessory: String, Codable, CaseIterable, Identifiable {
    case noneHead
    case noneNeck
    case geekGlasses
    case antennaCrown
    case astroHelmet
    case aiHalo
    case pixelScarf
    case laserCape

    var id: String { rawValue }

    var slot: RobotAccessorySlot {
        switch self {
        case .noneHead, .geekGlasses, .antennaCrown, .astroHelmet, .aiHalo:
            return .head
        case .noneNeck, .pixelScarf, .laserCape:
            return .neck
        }
    }

    var isNone: Bool {
        self == .noneHead || self == .noneNeck
    }

    var costCoins: Int {
        switch self {
        case .noneHead, .noneNeck: return 0
        case .geekGlasses: return 40
        case .pixelScarf: return 60
        case .antennaCrown: return 100
        case .astroHelmet: return 140
        case .laserCape: return 180
        case .aiHalo: return 240
        }
    }

    var symbolName: String {
        switch self {
        case .noneHead, .noneNeck: return "nosign"
        case .geekGlasses: return "eyeglasses"
        case .antennaCrown: return "crown.fill"
        case .astroHelmet: return "globe.americas.fill"
        case .aiHalo: return "sparkles"
        case .pixelScarf: return "wind"
        case .laserCape: return "bolt.shield.fill"
        }
    }

    func title(_ lang: AppLanguage) -> String {
        switch self {
        case .noneHead: return lang == .zhHans ? "无头饰" : "No Headgear"
        case .noneNeck: return lang == .zhHans ? "无披风" : "No Cape"
        case .geekGlasses: return lang == .zhHans ? "极客眼镜" : "Geek Glasses"
        case .antennaCrown: return lang == .zhHans ? "天线王冠" : "Code Crown"
        case .astroHelmet: return lang == .zhHans ? "星际护目" : "Astro Visor"
        case .aiHalo: return lang == .zhHans ? "AI 光环" : "AI Halo"
        case .pixelScarf: return lang == .zhHans ? "像素围巾" : "Pixel Scarf"
        case .laserCape: return lang == .zhHans ? "星辰披风" : "Star Cape"
        }
    }

    static var shopItems: [RobotAccessory] {
        [.geekGlasses, .pixelScarf, .antennaCrown, .astroHelmet, .laserCape, .aiHalo]
    }
}

struct AchievementBadge: Identifiable, Hashable {
    let id: String
    let iconName: String
    let colorHex: UInt
    let title: LText
    let subtitle: LText
    let isUnlocked: Bool
}

struct SandboxProject: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var rows: Int
    var cols: Int
    var grid: [[TileType]]
    var startPos: GridPos
    var startDir: Direction
    var mainBlocks: [CodeBlock]
    var functionBlocks: [CodeBlock]
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        rows: Int = 6,
        cols: Int = 6,
        grid: [[TileType]],
        startPos: GridPos = GridPos(row: 5, col: 0),
        startDir: Direction = .right,
        mainBlocks: [CodeBlock] = [],
        functionBlocks: [CodeBlock] = [],
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.rows = rows
        self.cols = cols
        self.grid = grid
        self.startPos = startPos
        self.startDir = startDir
        self.mainBlocks = mainBlocks
        self.functionBlocks = functionBlocks
        self.updatedAt = updatedAt
    }
}

struct DailyActivityRecord: Codable, Hashable {
    var dateKey: String
    var levelsCleared: Int
    var blocksRun: Int
}

struct PlayerProfile: Codable {
    var nickname: String = ""
    var hasCompletedOnboarding: Bool = false
    var language: AppLanguage = .zhHans
    var selectedGrade: GradeLevel = .grade1
    var xp: Int = 0
    var coins: Int = 60
    var batteries: Int = 3
    var hearts: Int = 5
    var maxHearts: Int = 5
    var streakDays: Int = 1
    var lastActiveDateKey: String = ""
    var completedDailyDateKeys: Set<String> = []
    var clearedDebugIds: Set<String> = []
    var completedAILabIds: Set<String> = []
    var bestSprintScore: Int = 0
    var totalBlocksExecuted: Int = 0
    var totalCodeRuns: Int = 0
    var levelStars: [String: Int] = [:]
    var ownedAccessories: Set<RobotAccessory> = [.noneHead, .noneNeck]
    var equippedHead: RobotAccessory = .noneHead
    var equippedNeck: RobotAccessory = .noneNeck
    var dailyGoalLevels: Int = 2
    var activityHistory: [DailyActivityRecord] = []
    var sandboxProjects: [SandboxProject] = []

    var robotStage: RobotStage {
        RobotStage.stage(for: xp)
    }

    var totalStars: Int {
        levelStars.values.reduce(0, +)
    }

    var clearedLevelCount: Int {
        levelStars.values.filter { $0 > 0 }.count
    }
}
