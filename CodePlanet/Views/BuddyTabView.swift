import SwiftUI

/// Robot companion "比特 (Bit)" growth lab: 5 evolution stages, battery feeding, interactive quotes, and 6 wearable accessories.
struct BuddyTabView: View {
    @EnvironmentObject private var store: AppStore
    @State private var mood: RobotMood = .happy
    @State private var speechQuote: LText = LText(
        zh: "哔哔！今天也一起写出超酷的程序吧！点我头顶打个招呼～",
        en: "Beep boop! Ready to code something awesome today? Tap me to say hi!"
    )

    private var lang: AppLanguage { store.lang }
    private var stage: RobotStage { store.profile.robotStage }

    private var nextStage: RobotStage? {
        RobotStage.allCases.first(where: { $0.rawValue == stage.rawValue + 1 })
    }

    private var progressToNext: Double {
        guard let nxt = nextStage else { return 1.0 }
        let span = max(1, nxt.minXP - stage.minXP)
        return min(1.0, max(0.0, Double(store.profile.xp - stage.minXP) / Double(span)))
    }

    private let funQuotes: [LText] = [
        LText(zh: "你知道吗？Bug 遇到冷静单步调试的小程序员就会乖乖投降！", en: "Fun fact: Bugs surrender fast when you use Step-by-Step Debugging!"),
        LText(zh: "循环能让 100 步的代码变成 2 块积木，是不是超像魔法？", en: "Loops turn 100 steps into 2 blocks — pure coding magic!"),
        LText(zh: "给我充一颗能量电池，我的量子芯片就能进化升级哦！", en: "Feed me an Energy Battery to evolve my quantum core!"),
        LText(zh: "AI 不是魔法，它是靠你喂给它的好数据学会本领的！", en: "AI isn't magic—it learns directly from the training data you give it!"),
        LText(zh: "嘿嘿，被你摸头感觉内存都清凉了 5 度！", en: "Hehe! Head pats cool my CPU down by 5 degrees!")
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0xEAF4FF), AppTheme.canvas], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Header with coins & batteries
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lang == .zhHans ? "机器宠 · 比特" : "Robot Buddy · Bit")
                                .font(.system(size: 24, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                            Text(stage.title(lang))
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(AppTheme.blue)
                        }
                        Spacer()

                        HStack(spacing: 8) {
                            statBadge(icon: "battery.100.bolt", color: AppTheme.green, value: "\(store.profile.batteries)")
                            statBadge(icon: "bitcoinsign.circle.fill", color: AppTheme.orange, value: "\(store.profile.coins)")
                        }
                    }

                    // Interactive Bit Stage Card
                    VStack(spacing: 14) {
                        Button {
                            SoundManager.shared.playPetHappy()
                            HapticsManager.shared.tap()
                            mood = .cheering
                            speechQuote = funQuotes.randomElement() ?? speechQuote
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                mood = .happy
                            }
                        } label: {
                            RobotMascotView(
                                stage: stage,
                                headAccessory: store.profile.equippedHead,
                                neckAccessory: store.profile.equippedNeck,
                                mood: mood,
                                size: 152
                            )
                        }
                        .buttonStyle(.plain)

                        Text(speechQuote.value(lang))
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0xF1F5F9)))

                        // Evolution Progress Bar
                        VStack(spacing: 6) {
                            HStack {
                                Text("Lv.\(stage.rawValue + 1) \(stage.title(lang))")
                                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                                    .foregroundColor(AppTheme.textPrimary)
                                Spacer()
                                if let nxt = nextStage {
                                    Text("\(store.profile.xp) / \(nxt.minXP) XP")
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundColor(AppTheme.violet)
                                } else {
                                    Text("MAX · \(store.profile.xp) XP")
                                        .font(.system(size: 12, weight: .black, design: .rounded))
                                        .foregroundColor(AppTheme.goldDeep)
                                }
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color(hex: 0xE2EAF2))
                                    Capsule()
                                        .fill(LinearGradient(colors: [AppTheme.blue, AppTheme.violet], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: max(10, geo.size.width * CGFloat(progressToNext)))
                                }
                            }
                            .frame(height: 10)
                        }

                        // Feed Battery & Buy Battery Buttons
                        HStack(spacing: 10) {
                            Button {
                                if store.feedBattery() {
                                    SoundManager.shared.playPetHappy()
                                    HapticsManager.shared.success()
                                    mood = .cheering
                                    speechQuote = LText(zh: "能量满满 +35 XP！比特感觉算力飙升！", en: "Charged +35 XP! Bit's brainpower is soaring!")
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { mood = .happy }
                                } else {
                                    SoundManager.shared.playError()
                                    speechQuote = LText(zh: "能量电池用完啦！首次通关或用 25 星币可以补充～", en: "Out of batteries! Clear new levels or buy one for 25 coins!")
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "bolt.batteryblock.fill")
                                    Text(lang == .zhHans ? "喂电池 (\(store.profile.batteries))" : "Feed (\(store.profile.batteries))")
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(ChunkyButtonStyle(
                                fill: store.profile.batteries > 0 ? AppTheme.green : Color(hex: 0xCBD5E1),
                                shadow: store.profile.batteries > 0 ? AppTheme.greenDeep : Color(hex: 0x94A3B8)
                            ))

                            Button {
                                if store.buyBatteryWithCoins() {
                                    SoundManager.shared.playCoin()
                                    HapticsManager.shared.tap()
                                } else {
                                    SoundManager.shared.playError()
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "plus.circle.fill")
                                    Text(lang == .zhHans ? "买电池 25🪙" : "Buy 25🪙")
                                }
                            }
                            .buttonStyle(ChunkyButtonStyle(
                                fill: store.profile.coins >= 25 ? AppTheme.orange : Color(hex: 0xCBD5E1),
                                shadow: store.profile.coins >= 25 ? AppTheme.orangeDeep : Color(hex: 0x94A3B8),
                                horizontalPadding: 14
                            ))
                        }
                    }
                    .planetCard(cornerRadius: 24, padding: 18)

                    // 6 Wearable Accessories Shop
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(lang == .zhHans ? "比特装扮衣橱" : "Bit's Wardrobe")
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Button(lang == .zhHans ? "卸下装扮" : "Unequip All") {
                                SoundManager.shared.playTap()
                                store.equip(.noneHead)
                                store.equip(.noneNeck)
                            }
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                        }

                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                            ForEach(RobotAccessory.shopItems) { item in
                                let owned = store.profile.ownedAccessories.contains(item)
                                let equipped = store.profile.equippedHead == item || store.profile.equippedNeck == item

                                Button {
                                    if store.buyOrEquip(item) {
                                        SoundManager.shared.playCoin()
                                        HapticsManager.shared.success()
                                        mood = .cheering
                                        speechQuote = LText(
                                            zh: "哇！戴上「\(item.title(.zhHans))」是不是超酷的程序员？",
                                            en: "Whoa! Look at me rocking the \(item.title(.en))!"
                                        )
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { mood = .happy }
                                    } else {
                                        SoundManager.shared.playError()
                                        HapticsManager.shared.error()
                                    }
                                } label: {
                                    VStack(spacing: 8) {
                                        Image(systemName: item.symbolName)
                                            .font(.system(size: 26, weight: .bold))
                                            .foregroundColor(equipped ? .white : AppTheme.violet)
                                            .frame(width: 50, height: 50)
                                            .background(Circle().fill(equipped ? AppTheme.violet : AppTheme.violet.opacity(0.14)))

                                        Text(item.title(lang))
                                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                                            .foregroundColor(AppTheme.textPrimary)

                                        Text(
                                            equipped
                                            ? (lang == .zhHans ? "已穿戴" : "Equipped")
                                            : (owned ? (lang == .zhHans ? "点击穿戴" : "Equip") : "\(item.costCoins) 🪙")
                                        )
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundColor(equipped ? AppTheme.greenDeep : (owned ? AppTheme.blue : AppTheme.orangeDeep))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Capsule().fill(equipped ? AppTheme.green.opacity(0.16) : Color(hex: 0xF1F5F9)))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .fill(Color.white)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                    .stroke(equipped ? AppTheme.violet : AppTheme.border, lineWidth: equipped ? 2.2 : 1.5)
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .planetCard(cornerRadius: 22, padding: 16)
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 32)
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func statBadge(icon: String, color: Color, value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.white))
        .overlay(Capsule().stroke(AppTheme.border, lineWidth: 1.2))
    }
}
