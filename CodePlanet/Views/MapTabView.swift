import SwiftUI

/// Duolingo-style winding planet adventure map across Grades 1–6 with Top HUD, Grade Switcher, Daily Mission, and Stage Preview.
struct MapTabView: View {
    @EnvironmentObject private var store: AppStore
    let onStartSession: (CodeSessionMode) -> Void
    let onOpenAILab: () -> Void

    @State private var showGradePicker = false
    @State private var showHeartSheet = false
    @State private var selectedLevel: CodingLevel? = nil

    private var grade: GradeLevel { store.profile.selectedGrade }
    private var lang: AppLanguage { store.lang }
    private var units: [PlanetUnit] { LevelCatalog.units(for: grade) }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: grade.softBgHex), AppTheme.canvas],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                topHudBar
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.96))
                    .overlay(Rectangle().fill(AppTheme.border).frame(height: 1), alignment: .bottom)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        planetHeaderCard
                        dailyMissionBanner
                        windingMapUnits
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .padding(.bottom, 36)
                    .frame(maxWidth: 580)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .sheet(isPresented: $showGradePicker) {
            GradeSwitcherSheet(currentGrade: grade, lang: lang, store: store) { picked in
                SoundManager.shared.playTap()
                HapticsManager.shared.tap()
                store.selectGrade(picked)
                showGradePicker = false
            }
        }
        .sheet(isPresented: $showHeartSheet) {
            HeartRecoverySheet(
                lang: lang,
                hearts: store.profile.hearts,
                coins: store.profile.coins,
                onRestoreCoins: {
                    if store.restoreHeartWithCoins() {
                        SoundManager.shared.playCoin()
                        HapticsManager.shared.success()
                        showHeartSheet = false
                    }
                },
                onOpenDebug: {
                    showHeartSheet = false
                    if let first = LevelCatalog.debugChallenges.first {
                        onStartSession(.debug(first))
                    }
                }
            )
        }
        .sheet(item: $selectedLevel) { lvl in
            LevelPreviewSheet(
                level: lvl,
                lang: lang,
                stars: store.stars(for: lvl),
                hearts: store.profile.hearts,
                onPlay: {
                    selectedLevel = nil
                    if store.profile.hearts > 0 {
                        onStartSession(.level(lvl))
                    } else {
                        showHeartSheet = true
                    }
                },
                onOpenAILab: lvl.opensAILab ? {
                    selectedLevel = nil
                    onOpenAILab()
                } : nil
            )
        }
    }

    // MARK: - Top HUD

    private var topHudBar: some View {
        HStack(spacing: 8) {
            Button {
                SoundManager.shared.playTap()
                showGradePicker = true
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: grade.symbolName)
                        .font(.system(size: 12, weight: .bold))
                    Text(grade.title(lang))
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(Color(hex: grade.primaryHex))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Spacer()

            hudPill(icon: "flame.fill", color: AppTheme.orange, value: "\(store.profile.streakDays)")

            Button {
                SoundManager.shared.playTap()
                showHeartSheet = true
            } label: {
                hudPill(icon: "heart.fill", color: AppTheme.coral, value: "\(store.profile.hearts)")
            }
            .buttonStyle(.plain)

            hudPill(icon: "bitcoinsign.circle.fill", color: AppTheme.goldDeep, value: "\(store.profile.coins)")

            Button {
                SoundManager.shared.playTap()
                store.toggleLanguage()
            } label: {
                Text(lang.shortBadge)
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundColor(AppTheme.blue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(AppTheme.blue.opacity(0.12)))
            }
            .buttonStyle(.plain)
        }
    }

    private func hudPill(icon: String, color: Color, value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Capsule().fill(Color(hex: 0xF1F5F9)))
    }

    // MARK: - Planet Header & Daily Banner

    private var planetHeaderCard: some View {
        HStack(spacing: 14) {
            RobotMascotView(
                stage: store.profile.robotStage,
                headAccessory: store.profile.equippedHead,
                neckAccessory: store.profile.equippedNeck,
                mood: .happy,
                size: 74
            )

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(grade.planetName(lang))
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                }
                Text(grade.summary(lang))
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.92))

                // Mastery progress bar
                let prog = store.gradeMasteryProgress(grade)
                HStack(spacing: 8) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.28))
                            Capsule()
                                .fill(Color.white)
                                .frame(width: max(8, geo.size.width * CGFloat(prog)))
                        }
                    }
                    .frame(height: 8)
                    Text("\(Int(prog * 100))%")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
                .padding(.top, 2)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: grade.primaryHex), Color(hex: grade.deepHex)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color(hex: grade.primaryHex).opacity(0.32), radius: 12, y: 6)
        )
    }

    private var dailyMissionBanner: some View {
        let done = store.todayClearedLevels
        let goal = store.profile.dailyGoalLevels
        let ratio = min(1.0, Double(done) / Double(max(1, goal)))
        return HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.gold.opacity(0.22))
                    .frame(width: 44, height: 44)
                Image(systemName: done >= goal ? "checkmark.seal.fill" : "bolt.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(done >= goal ? AppTheme.green : AppTheme.orange)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(lang == .zhHans ? "今日编程目标" : "Daily Coding Goal")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                    Text("\(done)/\(goal) \(lang == .zhHans ? "关" : "lvls")")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.blue)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(hex: 0xE2EAF2))
                        Capsule()
                            .fill(done >= goal ? AppTheme.green : AppTheme.blue)
                            .frame(width: max(8, geo.size.width * CGFloat(ratio)))
                    }
                }
                .frame(height: 8)
            }
        }
        .planetCard(cornerRadius: 18, padding: 13)
    }

    // MARK: - Winding Map Units

    private var windingMapUnits: some View {
        VStack(spacing: 22) {
            ForEach(units) { unit in
                VStack(spacing: 16) {
                    // Unit Header Banner
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(hex: grade.primaryHex).opacity(0.15))
                                .frame(width: 42, height: 42)
                            Image(systemName: unit.iconName)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color(hex: grade.primaryHex))
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(lang == .zhHans ? "第 \(unit.unitIndex) 单元 · \(unit.title.zh)" : "Unit \(unit.unitIndex) · \(unit.title.en)")
                                .font(.system(size: 16, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                            Text(unit.subtitle.value(lang))
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        Spacer()
                    }
                    .planetCard(cornerRadius: 18, padding: 12)

                    // Winding Path Nodes
                    VStack(spacing: 20) {
                        ForEach(Array(unit.levels.enumerated()), id: \.element.id) { idx, lvl in
                            let xOffset: CGFloat = idx == 0 ? -48 : (idx == 1 ? 52 : 0)
                            let unlocked = store.isUnlocked(lvl)
                            let stars = store.stars(for: lvl)

                            VStack(spacing: 6) {
                                Button {
                                    SoundManager.shared.playTap()
                                    HapticsManager.shared.tap()
                                    if unlocked {
                                        selectedLevel = lvl
                                    }
                                } label: {
                                    ZStack {
                                        // 3D base shadow disc
                                        Circle()
                                            .fill(unlocked ? Color(hex: grade.deepHex) : Color(hex: 0xCBD5E1))
                                            .frame(width: 78, height: 78)
                                            .offset(y: 6)

                                        // Main glossy node
                                        Circle()
                                            .fill(
                                                unlocked
                                                ? (lvl.stageKind == .boss ? AppTheme.gold : Color(hex: grade.primaryHex))
                                                : Color(hex: 0xE2E8F0)
                                            )
                                            .frame(width: 78, height: 78)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.white, lineWidth: 4)
                                            )

                                        Image(systemName: !unlocked ? "lock.fill" : (lvl.stageKind == .boss ? "crown.fill" : (lvl.isDebugLevel ? "ant.fill" : "play.fill")))
                                            .font(.system(size: 26, weight: .black))
                                            .foregroundColor(unlocked ? .white : Color(hex: 0x94A3B8))
                                    }
                                }
                                .buttonStyle(.plain)

                                // Stars underneath node
                                HStack(spacing: 3) {
                                    ForEach(1...3, id: \.self) { s in
                                        Image(systemName: s <= stars ? "star.fill" : "star")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(s <= stars ? AppTheme.gold : Color(hex: 0xCBD5E1))
                                    }
                                }

                                Text(lvl.title.value(lang))
                                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                                    .foregroundColor(unlocked ? AppTheme.textPrimary : AppTheme.textSecondary)

                                Text(lvl.conceptTag.value(lang))
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundColor(unlocked ? Color(hex: grade.deepHex) : Color(hex: 0x94A3B8))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Capsule().fill(Color.white.opacity(0.9)))
                            }
                            .offset(x: xOffset)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
        }
    }
}

// MARK: - Supporting Sheets

private struct GradeSwitcherSheet: View {
    let currentGrade: GradeLevel
    let lang: AppLanguage
    let store: AppStore
    let onSelect: (GradeLevel) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(GradeLevel.allCases) { g in
                        let selected = g == currentGrade
                        let prog = store.gradeMasteryProgress(g)
                        Button {
                            onSelect(g)
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(hex: g.primaryHex))
                                        .frame(width: 48, height: 48)
                                    Image(systemName: g.symbolName)
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text("\(g.title(lang)) · \(g.planetName(lang))")
                                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                                            .foregroundColor(AppTheme.textPrimary)
                                        Spacer()
                                        Text("\(Int(prog * 100))%")
                                            .font(.system(size: 12, weight: .bold, design: .rounded))
                                            .foregroundColor(Color(hex: g.deepHex))
                                    }
                                    Text(g.summary(lang))
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                if selected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(hex: g.primaryHex))
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(selected ? Color(hex: g.softBgHex) : Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(selected ? Color(hex: g.primaryHex) : AppTheme.border, lineWidth: selected ? 2 : 1.5)
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(AppTheme.canvas.ignoresSafeArea())
            .navigationTitle(lang == .zhHans ? "切换小学年级星球" : "Switch Coding Planet")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct LevelPreviewSheet: View {
    let level: CodingLevel
    let lang: AppLanguage
    let stars: Int
    let hearts: Int
    let onPlay: () -> Void
    let onOpenAILab: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            Capsule()
                .fill(Color(hex: 0xCBD5E1))
                .frame(width: 44, height: 5)
                .padding(.top, 10)

            HStack(spacing: 8) {
                Text(level.stageKind.badgeTitle(lang))
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color(hex: level.grade.primaryHex)))

                Text(level.conceptTag.value(lang))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: level.grade.deepHex))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color(hex: level.grade.softBgHex)))
            }

            Text(level.title.value(lang))
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            Text(level.objective.value(lang))
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            HStack(spacing: 14) {
                Label("\(level.parBlocks) \(lang == .zhHans ? "积木三星" : "blocks 3★")", systemImage: "cube.fill")
                Label("\(stars)/3 ★", systemImage: "star.fill")
            }
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundColor(AppTheme.textPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color(hex: 0xF1F5F9)))

            Button(action: onPlay) {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill")
                    Text(hearts > 0 ? (lang == .zhHans ? "开始编程闯关" : "Start Coding") : (lang == .zhHans ? "先恢复红心体力" : "Restore Hearts First"))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(
                fill: Color(hex: level.grade.primaryHex),
                shadow: Color(hex: level.grade.deepHex)
            ))

            if let openLab = onOpenAILab {
                Button(action: openLab) {
                    HStack(spacing: 6) {
                        Image(systemName: "brain.head.profile")
                        Text(lang == .zhHans ? "直接体验 AI 训练实验室" : "Launch AI Classifier Lab")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(fill: AppTheme.violet, shadow: AppTheme.violetDeep))
            }

            Spacer(minLength: 8)
        }
        .padding(.horizontal, 22)
        .presentationDetents([.medium])
    }
}

private struct HeartRecoverySheet: View {
    let lang: AppLanguage
    let hearts: Int
    let coins: Int
    let onRestoreCoins: () -> Void
    let onOpenDebug: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Capsule().fill(Color(hex: 0xCBD5E1)).frame(width: 44, height: 5).padding(.top, 10)
            Image(systemName: "heart.circle.fill")
                .font(.system(size: 56))
                .foregroundColor(AppTheme.coral)
            Text(lang == .zhHans ? "红心体力：\(hearts) / 5" : "Hearts: \(hearts) / 5")
                .font(.system(size: 22, weight: .heavy, design: .rounded))
            Text(lang == .zhHans ? "通关捉虫营可以免费恢复红心，或者用 20 星币一键补满！" : "Fix a bug in Debug Camp to recover a heart for free, or refill all for 20 coins!")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)

            Button(action: onOpenDebug) {
                HStack(spacing: 6) {
                    Image(systemName: "ant.fill")
                    Text(lang == .zhHans ? "去捉虫营免费回血" : "Play Debug Camp (+1 Heart)")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(fill: AppTheme.green, shadow: AppTheme.greenDeep))

            Button(action: onRestoreCoins) {
                HStack(spacing: 6) {
                    Image(systemName: "bitcoinsign.circle.fill")
                    Text(lang == .zhHans ? "20 星币一键满血（当前 \(coins)）" : "Refill Full for 20 Coins (\(coins))")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(
                fill: coins >= 20 && hearts < 5 ? AppTheme.orange : Color(hex: 0xCBD5E1),
                shadow: coins >= 20 && hearts < 5 ? AppTheme.orangeDeep : Color(hex: 0x94A3B8)
            ))
            .disabled(coins < 20 || hearts >= 5)

            Spacer()
        }
        .padding(.horizontal, 22)
        .presentationDetents([.medium])
    }
}
