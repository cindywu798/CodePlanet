import Combine
import SwiftUI

/// 60-second CS & AI Thinking Lightning Quiz Sprint.
struct ConceptSprintView: View {
    @ObservedObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var questions: [ConceptQuizQuestion] = LevelCatalog.conceptQuestions.shuffled()
    @State private var currentIndex: Int = 0
    @State private var timeRemaining: Int = 60
    @State private var score: Int = 0
    @State private var combo: Int = 0
    @State private var pickedOption: Int? = nil
    @State private var isFinished: Bool = false
    @State private var earnedSummary: (xp: Int, coins: Int)? = nil

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private var lang: AppLanguage { store.lang }
    private var currentQ: ConceptQuizQuestion { questions[currentIndex % questions.count] }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0xEAF4FF), AppTheme.canvas], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                // Header
                HStack {
                    Button {
                        SoundManager.shared.playTap()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .black))
                            .foregroundColor(AppTheme.textSecondary)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(Color.white))
                            .overlay(Circle().stroke(AppTheme.border, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    HStack(spacing: 6) {
                        Image(systemName: "timer")
                            .foregroundColor(timeRemaining <= 10 ? AppTheme.coral : AppTheme.blue)
                        Text("\(timeRemaining)s")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundColor(timeRemaining <= 10 ? AppTheme.coral : AppTheme.textPrimary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white))

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(AppTheme.orange)
                        Text("\(score)")
                            .font(.system(size: 17, weight: .black, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white))
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)

                // Timer progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(hex: 0xE2EAF2))
                        Capsule()
                            .fill(timeRemaining <= 10 ? AppTheme.coral : AppTheme.blue)
                            .frame(width: max(6, geo.size.width * CGFloat(timeRemaining) / 60.0))
                    }
                }
                .frame(height: 8)
                .padding(.horizontal, 16)

                if isFinished {
                    finishedCard
                } else {
                    questionCard
                }

                Spacer()
            }
            .frame(maxWidth: 560)
        }
        .onReceive(timer) { _ in
            guard !isFinished else { return }
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                finishSprint()
            }
        }
    }

    private var questionCard: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(currentQ.tag.value(lang))
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(AppTheme.violet))

                    if combo >= 2 {
                        Text("🔥 \(combo) Combo!")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundColor(AppTheme.orange)
                    }
                    Spacer()
                }

                Text(currentQ.prompt.value(lang))
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 10) {
                    ForEach(Array(currentQ.options.enumerated()), id: \.offset) { idx, opt in
                        let isPicked = pickedOption == idx
                        let isCorrect = idx == currentQ.correctIndex
                        let bg: Color = {
                            guard pickedOption != nil else { return Color.white }
                            if isCorrect { return Color(hex: 0xDCFCE7) }
                            if isPicked { return Color(hex: 0xFEE2E2) }
                            return Color.white.opacity(0.7)
                        }()
                        let border: Color = {
                            guard pickedOption != nil else { return AppTheme.border }
                            if isCorrect { return AppTheme.green }
                            if isPicked { return AppTheme.coral }
                            return AppTheme.border
                        }()

                        Button {
                            selectOption(idx)
                        } label: {
                            HStack {
                                Text(opt.value(lang))
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .foregroundColor(AppTheme.textPrimary)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                                if pickedOption != nil && isCorrect {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.green)
                                } else if isPicked && !isCorrect {
                                    Image(systemName: "xmark.circle.fill").foregroundColor(AppTheme.coral)
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(bg)
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(border, lineWidth: 2))
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(pickedOption != nil)
                    }
                }

                if pickedOption != nil {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "sparkles").foregroundColor(AppTheme.blue)
                        Text(currentQ.explanation.value(lang))
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0xEFF6FF)))

                    Button {
                        SoundManager.shared.playTap()
                        pickedOption = nil
                        currentIndex += 1
                    } label: {
                        Text(lang == .zhHans ? "下一题 →" : "Next Question →")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ChunkyButtonStyle(fill: AppTheme.blue, shadow: AppTheme.blueDeep))
                }
            }
            .padding(18)
        }
    }

    private var finishedCard: some View {
        VStack(spacing: 16) {
            RobotMascotView(
                stage: store.profile.robotStage,
                headAccessory: store.profile.equippedHead,
                neckAccessory: store.profile.equippedNeck,
                mood: .cheering,
                size: 106
            )
            Text(lang == .zhHans ? "闪电赛结束！" : "Sprint Complete!")
                .font(.system(size: 24, weight: .heavy, design: .rounded))
            Text(lang == .zhHans ? "60 秒内答对 \(score) 题！（最高纪录 \(store.profile.bestSprintScore) 题）" : "Scored \(score) in 60s! (Best: \(store.profile.bestSprintScore))")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)

            if let e = earnedSummary {
                HStack(spacing: 12) {
                    Text("+\(e.xp) XP")
                    Text("+\(e.coins) 🪙")
                }
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundColor(AppTheme.violet)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Capsule().fill(AppTheme.violet.opacity(0.14)))
            }

            Button {
                SoundManager.shared.playTap()
                questions = LevelCatalog.conceptQuestions.shuffled()
                currentIndex = 0
                timeRemaining = 60
                score = 0
                combo = 0
                pickedOption = nil
                isFinished = false
                earnedSummary = nil
            } label: {
                Text(lang == .zhHans ? "再来一局" : "Play Again")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(fill: AppTheme.green, shadow: AppTheme.greenDeep))

            Button {
                SoundManager.shared.playTap()
                dismiss()
            } label: {
                Text(lang == .zhHans ? "返回挑战营" : "Back to Arena")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(fill: Color(hex: 0xEEF4FB), shadow: Color(hex: 0xCBD5E1), foreground: AppTheme.textPrimary))
        }
        .planetCard(cornerRadius: 24, padding: 22)
        .padding(.horizontal, 20)
    }

    private func selectOption(_ idx: Int) {
        pickedOption = idx
        if idx == currentQ.correctIndex {
            score += 1
            combo += 1
            SoundManager.shared.playCorrect(combo: combo)
            HapticsManager.shared.success()
        } else {
            combo = 0
            SoundManager.shared.playError()
            HapticsManager.shared.error()
        }
    }

    private func finishSprint() {
        isFinished = true
        let rew = store.recordSprintFinish(score: score)
        earnedSummary = (rew.xpEarned, rew.coinsEarned)
        SoundManager.shared.playVictory()
        HapticsManager.shared.success()
    }
}
