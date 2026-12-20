import Foundation
import SwiftUI

/// Global observable persistence store for CodePlanet.
@MainActor
final class AppStore: ObservableObject {
    @Published var profile: PlayerProfile {
        didSet { save() }
    }

    private let storageKey = "CodePlanet.playerProfile.v1"
    #if DEBUG
    private var suppressPersistence = false
    #endif

    init() {
        if let data = UserDefaults.standard.data(forKey: "CodePlanet.playerProfile.v1"),
           var decoded = try? JSONDecoder().decode(PlayerProfile.self, from: data) {
            decoded.language = .en
            self.profile = decoded
        } else {
            self.profile = PlayerProfile()
        }
        refreshDailyStreakIfNeeded()
    }

    #if DEBUG
    func applyScreenshotDemoProfile() {
        suppressPersistence = true
        var demo = PlayerProfile()
        demo.hasCompletedOnboarding = true
        demo.nickname = "Leo"
        demo.language = .en
        demo.selectedGrade = .grade1
        demo.xp = 420
        demo.coins = 260
        demo.batteries = 4
        demo.hearts = 5
        demo.streakDays = 7
        demo.lastActiveDateKey = Self.todayKey()
        demo.levelStars = [
            "g1_u1_s1": 3,
            "g1_u1_s2": 3,
            "g1_u1_s3": 3,
            "g1_u2_s1": 2,
            "g2_u1_s1": 3,
            "g5_u1_s1": 3
        ]
        demo.ownedAccessories = [.noneHead, .noneNeck, .geekGlasses, .pixelScarf, .laserCape]
        demo.equippedHead = .geekGlasses
        demo.equippedNeck = .laserCape
        demo.completedAILabIds = ["ai_recycle"]
        demo.totalCodeRuns = 42
        demo.totalBlocksExecuted = 218
        demo.dailyGoalLevels = 2
        demo.activityHistory = [
            DailyActivityRecord(dateKey: Self.todayKey(), levelsCleared: 2, blocksRun: 28)
        ]
        self.profile = demo
    }
    #endif

    var lang: AppLanguage {
        .en
    }

    func t(_ zh: String, _ en: String) -> String {
        en
    }

    func save() {
        #if DEBUG
        if suppressPersistence { return }
        #endif
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    // MARK: - Date Helpers

    static func todayKey(from date: Date = Date()) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    private func refreshDailyStreakIfNeeded() {
        let today = Self.todayKey()
        if profile.lastActiveDateKey.isEmpty {
            profile.lastActiveDateKey = today
            profile.streakDays = 1
            return
        }
        if profile.lastActiveDateKey == today { return }

        let cal = Calendar(identifier: .gregorian)
        if let yesterday = cal.date(byAdding: .day, value: -1, to: Date()),
           profile.lastActiveDateKey == Self.todayKey(from: yesterday) {
            profile.streakDays += 1
        } else {
            profile.streakDays = 1
        }
        profile.hearts = profile.maxHearts
        profile.lastActiveDateKey = today
    }

    // MARK: - Onboarding & Settings

    func completeOnboarding(nickname: String, grade: GradeLevel, language: AppLanguage = .en) {
        profile.nickname = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.selectedGrade = grade
        profile.language = .en
        profile.hasCompletedOnboarding = true
        refreshDailyStreakIfNeeded()
    }

    func selectGrade(_ grade: GradeLevel) {
        profile.selectedGrade = grade
    }

    func setLanguage(_ language: AppLanguage) {
        profile.language = .en
    }

    func toggleLanguage() {
        profile.language = .en
    }

    func setDailyGoal(_ count: Int) {
        profile.dailyGoalLevels = min(5, max(1, count))
    }

    // MARK: - Progression & Stars

    func stars(for level: CodingLevel) -> Int {
        profile.levelStars[level.id] ?? 0
    }

    func isUnlocked(_ level: CodingLevel) -> Bool {
        let gradeLevels = LevelCatalog.levels(for: level.grade)
        guard let idx = gradeLevels.firstIndex(where: { $0.id == level.id }) else {
            return true
        }
        if idx == 0 { return true }
        let prev = gradeLevels[idx - 1]
        return (profile.levelStars[prev.id] ?? 0) > 0
    }

    func gradeMasteryProgress(_ grade: GradeLevel) -> Double {
        let levels = LevelCatalog.levels(for: grade)
        guard !levels.isEmpty else { return 0 }
        let cleared = levels.filter { (profile.levelStars[$0.id] ?? 0) > 0 }.count
        return Double(cleared) / Double(levels.count)
    }

    var todayClearedLevels: Int {
        let today = Self.todayKey()
        return profile.activityHistory.first(where: { $0.dateKey == today })?.levelsCleared ?? 0
    }

    func isDailyCompletedToday() -> Bool {
        profile.completedDailyDateKeys.contains(Self.todayKey())
    }

    func recordCodeRun(blocksCount: Int) {
        profile.totalCodeRuns += 1
        profile.totalBlocksExecuted += max(1, blocksCount)
        bumpTodayActivity(levelsDelta: 0, blocksDelta: max(1, blocksCount))
    }

    func recordLevelWin(mode: CodeSessionMode, stars: Int, blocksUsed: Int) -> (xpEarned: Int, coinsEarned: Int, batteryEarned: Bool) {
        let lvl = mode.level
        let clampedStars = min(3, max(1, stars))
        var xpEarned = 25 + clampedStars * 10
        var coinsEarned = 12 + clampedStars * 8
        var batteryEarned = false

        switch mode {
        case .level:
            let prev = profile.levelStars[lvl.id] ?? 0
            if clampedStars > prev {
                profile.levelStars[lvl.id] = clampedStars
            }
            if prev == 0 {
                xpEarned += 20
                coinsEarned += 15
                batteryEarned = true
            }
        case .daily(_, let dateKey):
            let firstToday = !profile.completedDailyDateKeys.contains(dateKey)
            profile.completedDailyDateKeys.insert(dateKey)
            if firstToday {
                xpEarned += 45
                coinsEarned += 35
                batteryEarned = true
            }
        case .debug:
            let firstTime = !profile.clearedDebugIds.contains(lvl.id)
            profile.clearedDebugIds.insert(lvl.id)
            if firstTime {
                xpEarned += 30
                coinsEarned += 20
                batteryEarned = true
            }
            if profile.hearts < profile.maxHearts {
                profile.hearts = min(profile.maxHearts, profile.hearts + 1)
            }
        }

        profile.xp += xpEarned
        profile.coins += coinsEarned
        if batteryEarned {
            profile.batteries += 1
        }
        bumpTodayActivity(levelsDelta: 1, blocksDelta: max(1, blocksUsed))
        return (xpEarned, coinsEarned, batteryEarned)
    }

    func recordAILabCompletion(scenarioId: String, accuracyPercent: Int) -> (xpEarned: Int, coinsEarned: Int) {
        let first = !profile.completedAILabIds.contains(scenarioId)
        if accuracyPercent >= 75 {
            profile.completedAILabIds.insert(scenarioId)
        }
        let xp = first ? 45 : 15
        let coins = first ? 30 : 10
        profile.xp += xp
        profile.coins += coins
        if first { profile.batteries += 1 }
        bumpTodayActivity(levelsDelta: 1, blocksDelta: 4)
        return (xp, coins)
    }

    func recordSprintFinish(score: Int) -> (xpEarned: Int, coinsEarned: Int) {
        if score > profile.bestSprintScore {
            profile.bestSprintScore = score
        }
        let xp = max(10, score * 4)
        let coins = max(8, score * 3)
        profile.xp += xp
        profile.coins += coins
        bumpTodayActivity(levelsDelta: score > 0 ? 1 : 0, blocksDelta: score)
        return (xp, coins)
    }

    func spendHeartOnMistake() {
        if profile.hearts > 0 {
            profile.hearts -= 1
        }
    }

    func restoreHeartWithCoins() -> Bool {
        guard profile.hearts < profile.maxHearts, profile.coins >= 20 else { return false }
        profile.coins -= 20
        profile.hearts = profile.maxHearts
        return true
    }

    func restoreOneHeartFree() {
        profile.hearts = min(profile.maxHearts, profile.hearts + 1)
    }

    // MARK: - Robot Buddy Care & Shop

    func feedBattery() -> Bool {
        guard profile.batteries > 0 else { return false }
        profile.batteries -= 1
        profile.xp += 35
        return true
    }

    func buyBatteryWithCoins() -> Bool {
        guard profile.coins >= 25 else { return false }
        profile.coins -= 25
        profile.batteries += 1
        return true
    }

    func buyOrEquip(_ item: RobotAccessory) -> Bool {
        if profile.ownedAccessories.contains(item) {
            equip(item)
            return true
        }
        guard profile.coins >= item.costCoins else { return false }
        profile.coins -= item.costCoins
        profile.ownedAccessories.insert(item)
        equip(item)
        return true
    }

    func equip(_ item: RobotAccessory) {
        switch item.slot {
        case .head:
            profile.equippedHead = item
        case .neck:
            profile.equippedNeck = item
        }
    }

    // MARK: - Sandbox Creations

    func saveSandboxProject(_ project: SandboxProject) {
        var copy = project
        copy.updatedAt = Date()
        if let idx = profile.sandboxProjects.firstIndex(where: { $0.id == copy.id }) {
            profile.sandboxProjects[idx] = copy
        } else {
            profile.sandboxProjects.insert(copy, at: 0)
            if profile.sandboxProjects.count > 12 {
                profile.sandboxProjects = Array(profile.sandboxProjects.prefix(12))
            }
        }
    }

    func deleteSandboxProject(id: UUID) {
        profile.sandboxProjects.removeAll { $0.id == id }
    }

    // MARK: - Activity History & 12 Badges

    private func bumpTodayActivity(levelsDelta: Int, blocksDelta: Int) {
        let today = Self.todayKey()
        if let idx = profile.activityHistory.firstIndex(where: { $0.dateKey == today }) {
            profile.activityHistory[idx].levelsCleared += levelsDelta
            profile.activityHistory[idx].blocksRun += blocksDelta
        } else {
            profile.activityHistory.append(DailyActivityRecord(dateKey: today, levelsCleared: levelsDelta, blocksRun: blocksDelta))
            if profile.activityHistory.count > 14 {
                profile.activityHistory = Array(profile.activityHistory.suffix(14))
            }
        }
    }

    func last7DaysActivity() -> [(label: String, count: Int)] {
        let cal = Calendar(identifier: .gregorian)
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "EEE"

        return (0..<7).reversed().map { offset in
            let date = cal.date(byAdding: .day, value: -offset, to: Date()) ?? Date()
            let key = Self.todayKey(from: date)
            let record = profile.activityHistory.first(where: { $0.dateKey == key })
            let label = offset == 0 ? "Now" : String(f.string(from: date).prefix(2))
            return (label: label, count: record?.levelsCleared ?? 0)
        }
    }

    func badges() -> [AchievementBadge] {
        [
            AchievementBadge(
                id: "b_first", iconName: "play.circle.fill", colorHex: 0x22C55E,
                title: LText(zh: "Hello World", en: "Hello World"),
                subtitle: LText(zh: "完成第 1 个编程关卡", en: "Clear your 1st coding level"),
                isUnlocked: profile.clearedLevelCount >= 1
            ),
            AchievementBadge(
                id: "b_loop", iconName: "repeat.circle.fill", colorHex: 0xFF8A2B,
                title: LText(zh: "循环魔法师", en: "Loop Wizard"),
                subtitle: LText(zh: "通关二年级全部关卡", en: "Clear all Grade 2 levels"),
                isUnlocked: gradeMasteryProgress(.grade2) >= 1.0
            ),
            AchievementBadge(
                id: "b_logic", iconName: "arrow.triangle.branch", colorHex: 0x2589FF,
                title: LText(zh: "逻辑指挥官", en: "Logic Commander"),
                subtitle: LText(zh: "通关三年级全部关卡", en: "Clear all Grade 3 levels"),
                isUnlocked: gradeMasteryProgress(.grade3) >= 1.0
            ),
            AchievementBadge(
                id: "b_func", iconName: "wand.and.stars", colorHex: 0xEC4899,
                title: LText(zh: "函数建筑师", en: "Function Builder"),
                subtitle: LText(zh: "通关四年级全部关卡", en: "Clear all Grade 4 levels"),
                isUnlocked: gradeMasteryProgress(.grade4) >= 1.0
            ),
            AchievementBadge(
                id: "b_python", iconName: "chevron.left.forwardslash.chevron.right", colorHex: 0x8B5CF6,
                title: LText(zh: "Python 小极客", en: "Python Rookie"),
                subtitle: LText(zh: "通关五年级全部关卡", en: "Clear all Grade 5 levels"),
                isUnlocked: gradeMasteryProgress(.grade5) >= 1.0
            ),
            AchievementBadge(
                id: "b_ai", iconName: "brain.head.profile", colorHex: 0x0EA5E9,
                title: LText(zh: "AI 训练师", en: "AI Trainer"),
                subtitle: LText(zh: "完成 1 次 AI 分类训练", en: "Complete 1 AI Lab training"),
                isUnlocked: !profile.completedAILabIds.isEmpty
            ),
            AchievementBadge(
                id: "b_debug", iconName: "ant.fill", colorHex: 0xEF4444,
                title: LText(zh: "捉虫特工", en: "Bug Hunter"),
                subtitle: LText(zh: "修复 3 个捉虫营关卡", en: "Fix 3 Debug Camp bugs"),
                isUnlocked: profile.clearedDebugIds.count >= 3
            ),
            AchievementBadge(
                id: "b_creator", iconName: "cube.fill", colorHex: 0x14B8A6,
                title: LText(zh: "小小创客", en: "Mini Maker"),
                subtitle: LText(zh: "在工坊保存 1 个自创关卡", en: "Save 1 custom Sandbox project"),
                isUnlocked: !profile.sandboxProjects.isEmpty
            ),
            AchievementBadge(
                id: "b_daily", iconName: "flame.fill", colorHex: 0xF59E0B,
                title: LText(zh: "每日算法家", en: "Daily Coder"),
                subtitle: LText(zh: "完成 1 次每日编程挑战", en: "Clear 1 Daily Challenge"),
                isUnlocked: !profile.completedDailyDateKeys.isEmpty
            ),
            AchievementBadge(
                id: "b_stars", iconName: "star.fill", colorHex: 0xEAB308,
                title: LText(zh: "星际收藏家", en: "Star Collector"),
                subtitle: LText(zh: "累计获得 30 颗闯关星星", en: "Collect 30 total stars"),
                isUnlocked: profile.totalStars >= 30
            ),
            AchievementBadge(
                id: "b_fashion", iconName: "crown.fill", colorHex: 0xD946EF,
                title: LText(zh: "机甲潮人", en: "Bot Stylist"),
                subtitle: LText(zh: "为比特收集 3 件装扮", en: "Unlock 3 Bit accessories"),
                isUnlocked: profile.ownedAccessories.filter { !$0.isNone }.count >= 3
            ),
            AchievementBadge(
                id: "b_grad", iconName: "graduationcap.fill", colorHex: 0x10B981,
                title: LText(zh: "码趣星大师", en: "CodePlanet Master"),
                subtitle: LText(zh: "累计通关 20 个关卡", en: "Clear 20 campaign levels"),
                isUnlocked: profile.clearedLevelCount >= 20
            )
        ]
    }

    func resetAllProgress() {
        var fresh = PlayerProfile()
        fresh.language = .en
        fresh.hasCompletedOnboarding = true
        fresh.lastActiveDateKey = Self.todayKey()
        profile = fresh
    }
}
