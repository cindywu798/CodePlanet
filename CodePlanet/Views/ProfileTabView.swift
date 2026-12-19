import SwiftUI

/// Growth Portfolio, 7-day bar chart, Grade 1-6 mastery progress, 12 badges, bilingual switcher, and Parent Settings.
struct ProfileTabView: View {
    @EnvironmentObject private var store: AppStore
    @State private var soundEnabled: Bool = !SoundManager.shared.isMuted
    @State private var hapticsEnabled: Bool = HapticsManager.shared.isEnabled
    @State private var showResetConfirm = false

    private var lang: AppLanguage { store.lang }

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    profileHeaderCard
                    summaryMetricsRow
                    weeklyActivityChart
                    gradeMasteryCard
                    badgesCard
                    settingsCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 36)
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
            }
        }
        .alert(lang == .zhHans ? "重置学习进度？" : "Reset All Progress?", isPresented: $showResetConfirm) {
            Button(lang == .zhHans ? "取消" : "Cancel", role: .cancel) {}
            Button(lang == .zhHans ? "确认重置" : "Reset", role: .destructive) {
                store.resetAllProgress()
            }
        } message: {
            Text(lang == .zhHans ? "将清空所有星星、金币、装扮和已保存的工坊作品，确定要重新开始吗？" : "This clears all stars, coins, accessories, and saved sandbox projects.")
        }
    }

    // MARK: - Profile Header

    private var profileHeaderCard: some View {
        let displayName = store.profile.nickname.isEmpty
            ? (lang == .zhHans ? "小小编程家" : "Young Coder")
            : store.profile.nickname

        return HStack(spacing: 14) {
            RobotMascotView(
                stage: store.profile.robotStage,
                headAccessory: store.profile.equippedHead,
                neckAccessory: store.profile.equippedNeck,
                mood: .happy,
                size: 72
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(displayName)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Text("\(store.profile.selectedGrade.title(lang)) · \(store.profile.robotStage.title(lang))")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.blue)
                Text(lang == .zhHans ? "已运行 \(store.profile.totalCodeRuns) 次程序 · 累计 \(store.profile.totalBlocksExecuted) 块积木" : "\(store.profile.totalCodeRuns) runs · \(store.profile.totalBlocksExecuted) blocks executed")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
            }
            Spacer()
        }
        .planetCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Summary Metrics

    private var summaryMetricsRow: some View {
        HStack(spacing: 10) {
            metricBox(icon: "star.fill", color: AppTheme.gold, value: "\(store.profile.totalStars)", label: lang == .zhHans ? "总星星" : "Stars")
            metricBox(icon: "flag.checkered", color: AppTheme.green, value: "\(store.profile.clearedLevelCount)/36", label: lang == .zhHans ? "已通关" : "Cleared")
            metricBox(icon: "flame.fill", color: AppTheme.orange, value: "\(store.profile.streakDays)", label: lang == .zhHans ? "连续打卡" : "Streak")
        }
    }

    private func metricBox(icon: String, color: Color, value: String, label: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
            Text(label)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .planetCard(cornerRadius: 18, padding: 12)
    }

    // MARK: - Weekly Chart

    private var weeklyActivityChart: some View {
        let days = store.last7DaysActivity()
        let maxCount = max(3, days.map { $0.count }.max() ?? 3)

        return VStack(alignment: .leading, spacing: 12) {
            Text(lang == .zhHans ? "近 7 天编程通关记录" : "Last 7 Days Coding Activity")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(days.enumerated()), id: \.offset) { idx, item in
                    let h = max(8.0, (Double(item.count) / Double(maxCount)) * 90.0)
                    let isToday = idx == days.count - 1
                    VStack(spacing: 6) {
                        Text("\(item.count)")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(isToday ? AppTheme.blue : AppTheme.textSecondary)
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(isToday ? AppTheme.blue : (item.count > 0 ? AppTheme.green : Color(hex: 0xE2EAF2)))
                            .frame(height: CGFloat(h))
                        Text(item.label)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(isToday ? AppTheme.blue : AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 132, alignment: .bottom)
        }
        .planetCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - 1-6 Grade Mastery

    private var gradeMasteryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(lang == .zhHans ? "小学 1–6 年级编程能力图谱" : "Grade 1–6 Coding Mastery")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            ForEach(GradeLevel.allCases) { g in
                let prog = store.gradeMasteryProgress(g)
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("\(g.title(lang)) · \(g.planetName(lang))")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Text("\(Int(prog * 100))%")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundColor(Color(hex: g.deepHex))
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color(hex: 0xE2EAF2))
                            Capsule()
                                .fill(Color(hex: g.primaryHex))
                                .frame(width: max(6, geo.size.width * CGFloat(prog)))
                        }
                    }
                    .frame(height: 8)
                }
            }
        }
        .planetCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - 12 Badges

    private var badgesCard: some View {
        let allBadges = store.badges()
        let unlockedCount = allBadges.filter { $0.isUnlocked }.count

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(lang == .zhHans ? "荣誉勋章墙" : "Achievement Badges")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text("\(unlockedCount)/\(allBadges.count)")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(AppTheme.goldDeep)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(allBadges) { badge in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(badge.isUnlocked ? Color(hex: badge.colorHex) : Color(hex: 0xE2E8F0))
                                .frame(width: 44, height: 44)
                            Image(systemName: badge.iconName)
                                .font(.system(size: 19, weight: .bold))
                                .foregroundColor(badge.isUnlocked ? .white : Color(hex: 0x94A3B8))
                        }
                        Text(badge.title.value(lang))
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundColor(badge.isUnlocked ? AppTheme.textPrimary : AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(badge.isUnlocked ? Color(hex: badge.colorHex).opacity(0.09) : Color(hex: 0xF8FAFC))
                    )
                }
            }
        }
        .planetCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Language & Parent Settings

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(lang == .zhHans ? "语言与家长设置" : "Language & Settings")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            // Bilingual switcher
            HStack {
                Label(lang == .zhHans ? "界面语言" : "Language", systemImage: "globe")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                Spacer()
                HStack(spacing: 4) {
                    ForEach(AppLanguage.allCases) { l in
                        Button {
                            SoundManager.shared.playTap()
                            store.setLanguage(l)
                        } label: {
                            Text(l.displayName)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(store.lang == l ? .white : AppTheme.textSecondary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(store.lang == l ? AppTheme.blue : Color(hex: 0xF1F5F9)))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Divider()

            Toggle(isOn: $soundEnabled) {
                Label(lang == .zhHans ? "编程音效" : "Sound Effects", systemImage: "speaker.wave.2.fill")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
            }
            .onChange(of: soundEnabled) { newVal in
                SoundManager.shared.isMuted = !newVal
            }

            Toggle(isOn: $hapticsEnabled) {
                Label(lang == .zhHans ? "震动触感" : "Haptic Feedback", systemImage: "iphone.radiowaves.left.and.right")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
            }
            .onChange(of: hapticsEnabled) { newVal in
                HapticsManager.shared.isEnabled = newVal
            }

            HStack {
                Label(lang == .zhHans ? "每日目标关卡" : "Daily Goal", systemImage: "target")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                Spacer()
                Stepper("\(store.profile.dailyGoalLevels) \(lang == .zhHans ? "关" : "lvls")", value: Binding(
                    get: { store.profile.dailyGoalLevels },
                    set: { store.setDailyGoal($0) }
                ), in: 1...5)
                .labelsHidden()
                Text("\(store.profile.dailyGoalLevels) \(lang == .zhHans ? "关" : "lvls")")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.blue)
                    .frame(width: 48, alignment: .trailing)
            }

            Divider()

            Button(role: .destructive) {
                showResetConfirm = true
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise.circle")
                    Text(lang == .zhHans ? "重置所有学习进度" : "Reset All Progress")
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.coral)
            }
            .buttonStyle(.plain)
        }
        .planetCard(cornerRadius: 22, padding: 16)
    }
}
