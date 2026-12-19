import SwiftUI

/// Challenge Arena Hub: Daily Algorithmic Challenge, AI Classifier Lab, 60s CS Sprint, and Debug Bug-Hunter Camp.
struct ChallengeTabView: View {
    @EnvironmentObject private var store: AppStore
    let onStartSession: (CodeSessionMode) -> Void
    let onOpenAILab: () -> Void
    let onOpenSprint: () -> Void

    private var lang: AppLanguage { store.lang }
    private var todayKey: String { AppStore.todayKey() }
    private var dailyLevel: CodingLevel { LevelCatalog.dailyChallenge(for: todayKey) }

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lang == .zhHans ? "编程挑战营" : "Coding Arena")
                                .font(.system(size: 24, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                            Text(lang == .zhHans ? "每日一题 · AI 实验室 · 捉虫特训 · 思维闪电赛" : "Daily Puzzle · AI Lab · Bug Hunter · 60s Sprint")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        Spacer()
                    }

                    // 1. Daily Challenge Hero Card
                    dailyChallengeCard

                    // 2. AI Lab + 60s Sprint side-by-side cards
                    HStack(spacing: 12) {
                        aiLabCard
                        sprintCard
                    }

                    // 3. Debug Bug-Hunter Camp
                    debugCampSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 32)
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var dailyChallengeCard: some View {
        let done = store.isDailyCompletedToday()
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 14, weight: .bold))
                    Text(todayKey)
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.white.opacity(0.22)))

                Spacer()

                if done {
                    Label(lang == .zhHans ? "今日已完成" : "Cleared Today", systemImage: "checkmark.seal.fill")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(hex: 0xFEF08A))
                } else {
                    Text(lang == .zhHans ? "+35 星币 · +1 电池" : "+35 Coins · +1 Battery")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.black.opacity(0.18)))
                }
            }

            Text(dailyLevel.title.value(lang))
                .font(.system(size: 21, weight: .heavy, design: .rounded))
                .foregroundColor(.white)

            Text(dailyLevel.objective.value(lang))
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.92))

            Button {
                onStartSession(.daily(dailyLevel, dateKey: todayKey))
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                    Text(done ? (lang == .zhHans ? "再次挑战今日题" : "Replay Daily Puzzle") : (lang == .zhHans ? "立即挑战每日一题" : "Play Today's Challenge"))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(
                fill: Color.white,
                shadow: Color(hex: 0xD97706),
                foreground: AppTheme.orangeDeep
            ))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(colors: [AppTheme.orange, Color(hex: 0xF59E0B)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: AppTheme.orange.opacity(0.32), radius: 12, y: 6)
        )
    }

    private var aiLabCard: some View {
        Button {
            SoundManager.shared.playTap()
            onOpenAILab()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AppTheme.violet.opacity(0.16))
                            .frame(width: 40, height: 40)
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(AppTheme.violet)
                    }
                    Spacer()
                    Text("\(store.profile.completedAILabIds.count)/\(LevelCatalog.aiScenarios.count)")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundColor(AppTheme.violet)
                }

                Text(lang == .zhHans ? "AI 训练实验室" : "AI Mini-Lab")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)

                Text(lang == .zhHans ? "贴标签、看分界线、教比特认世界！" : "Label data & train Bit's AI!")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .planetCard(cornerRadius: 20, padding: 14)
        }
        .buttonStyle(.plain)
    }

    private var sprintCard: some View {
        Button {
            SoundManager.shared.playTap()
            onOpenSprint()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AppTheme.cyan.opacity(0.16))
                            .frame(width: 40, height: 40)
                        Image(systemName: "bolt.circle.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(AppTheme.cyan)
                    }
                    Spacer()
                    Text(lang == .zhHans ? "最高 \(store.profile.bestSprintScore)" : "Best \(store.profile.bestSprintScore)")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundColor(AppTheme.cyanDeep)
                }

                Text(lang == .zhHans ? "60秒思维赛" : "60s CS Sprint")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)

                Text(lang == .zhHans ? "二进制、算法与 AI 趣味快问快答！" : "Fast binary, code & AI trivia!")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .planetCard(cornerRadius: 20, padding: 14)
        }
        .buttonStyle(.plain)
    }

    private var debugCampSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "ant.circle.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(AppTheme.coral)
                VStack(alignment: .leading, spacing: 1) {
                    Text(lang == .zhHans ? "Debug 捉虫特训营" : "Debug Bug-Hunter Camp")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(lang == .zhHans ? "找出程序故障并修复，每关免费恢复 +1 红心！" : "Fix broken programs to recover +1 Heart free!")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                Text("\(store.profile.clearedDebugIds.count)/\(LevelCatalog.debugChallenges.count)")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(AppTheme.coral)
            }

            VStack(spacing: 9) {
                ForEach(LevelCatalog.debugChallenges) { dbg in
                    let cleared = store.profile.clearedDebugIds.contains(dbg.id)
                    Button {
                        onStartSession(.debug(dbg))
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill((cleared ? AppTheme.green : AppTheme.coral).opacity(0.15))
                                    .frame(width: 40, height: 40)
                                Image(systemName: cleared ? "checkmark.circle.fill" : "ant.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(cleared ? AppTheme.green : AppTheme.coral)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(dbg.title.value(lang))
                                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                                    .foregroundColor(AppTheme.textPrimary)
                                Text(dbg.objective.value(lang))
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        .padding(11)
                        .background(
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .fill(Color(hex: 0xF8FAFC))
                                .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(AppTheme.border, lineWidth: 1.2))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .planetCard(cornerRadius: 22, padding: 15)
    }
}
