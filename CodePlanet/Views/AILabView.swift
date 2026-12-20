import SwiftUI

/// Interactive 2026 Elementary AI Literacy Lab: label data, visualize the learned 2D decision boundary, and test Bit on unseen items!
struct AILabView: View {
    @ObservedObject var store: AppStore
    var prefillDemo: Bool = false
    @Environment(\.dismiss) private var dismiss

    @State private var selectedScenarioIdx: Int = 0
    @State private var userLabels: [String: Int] = [:] // sample.id -> 0 or 1
    @State private var hasTested: Bool = false
    @State private var testPredictions: [String: Int] = [:]
    @State private var accuracyPercent: Int = 0
    @State private var rewardBanner: String? = nil

    private var lang: AppLanguage { store.lang }
    private var scenario: AILabScenario { LevelCatalog.aiScenarios[selectedScenarioIdx] }

    private var labeledClass0: [AISampleItem] {
        scenario.trainingPool.filter { userLabels[$0.id] == 0 }
    }

    private var labeledClass1: [AISampleItem] {
        scenario.trainingPool.filter { userLabels[$0.id] == 1 }
    }

    private var centroid0: CGPoint? {
        guard !labeledClass0.isEmpty else { return nil }
        let x = labeledClass0.map { $0.featureX }.reduce(0, +) / Double(labeledClass0.count)
        let y = labeledClass0.map { $0.featureY }.reduce(0, +) / Double(labeledClass0.count)
        return CGPoint(x: x, y: y)
    }

    private var centroid1: CGPoint? {
        guard !labeledClass1.isEmpty else { return nil }
        let x = labeledClass1.map { $0.featureX }.reduce(0, +) / Double(labeledClass1.count)
        let y = labeledClass1.map { $0.featureY }.reduce(0, +) / Double(labeledClass1.count)
        return CGPoint(x: x, y: y)
    }

    private var canTest: Bool {
        centroid0 != nil && centroid1 != nil
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Scenario picker pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(LevelCatalog.aiScenarios.enumerated()), id: \.element.id) { idx, sc in
                                let selected = idx == selectedScenarioIdx
                                let done = store.profile.completedAILabIds.contains(sc.id)
                                Button {
                                    SoundManager.shared.playTap()
                                    selectedScenarioIdx = idx
                                    resetLab()
                                } label: {
                                    HStack(spacing: 5) {
                                        if done {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(selected ? .white : AppTheme.green)
                                        }
                                        Text(sc.title.value(lang))
                                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                                    }
                                    .foregroundColor(selected ? .white : AppTheme.textPrimary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule().fill(selected ? AppTheme.violet : Color.white)
                                            .overlay(Capsule().stroke(selected ? AppTheme.violetDeep : AppTheme.border, lineWidth: 1.5))
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Intro card with Bit
                    HStack(spacing: 12) {
                        RobotMascotView(
                            stage: store.profile.robotStage,
                            headAccessory: store.profile.equippedHead,
                            neckAccessory: store.profile.equippedNeck,
                            mood: hasTested ? (accuracyPercent >= 75 ? .cheering : .thinking) : .coding,
                            size: 62
                        )
                        VStack(alignment: .leading, spacing: 4) {
                            Text(scenario.title.value(lang))
                                .font(.system(size: 17, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                            Text(scenario.subtitle.value(lang))
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                    }
                    .planetCard(cornerRadius: 18, padding: 12)

                    // Live 2D AI Feature Map & Decision Boundary
                    featureMapCard

                    // Step 1: Label Training Data
                    trainingCard

                    // Step 2: Test Unseen Items
                    testSectionCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 30)
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.canvas.ignoresSafeArea())
            .navigationTitle(lang == .zhHans ? "AI 分类训练实验室" : "AI Classifier Lab")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(lang == .zhHans ? "关闭" : "Close") {
                        SoundManager.shared.playTap()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(lang == .zhHans ? "清空" : "Reset") {
                        SoundManager.shared.playTap()
                        resetLab()
                    }
                }
            }
            #if DEBUG
            .onAppear {
                if prefillDemo && userLabels.isEmpty {
                    var labels: [String: Int] = [:]
                    for item in scenario.trainingPool {
                        labels[item.id] = item.trueClass
                    }
                    userLabels = labels
                    if let c0 = centroid0, let c1 = centroid1 {
                        var preds: [String: Int] = [:]
                        var hits = 0
                        for item in scenario.testSet {
                            let p = predictPoint(x: item.featureX, y: item.featureY, c0: c0, c1: c1)
                            preds[item.id] = p
                            if p == item.trueClass { hits += 1 }
                        }
                        testPredictions = preds
                        accuracyPercent = Int(round(Double(hits) / Double(max(1, scenario.testSet.count)) * 100.0))
                        hasTested = true
                    }
                }
            }
            #endif
        }
    }

    // MARK: - 2D Feature Map

    private var featureMapCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(lang == .zhHans ? "比特的「AI 脑图」（实时决策分界线）" : "Bit's AI Feature Map (Live Boundary)")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text("\(userLabels.count)/\(scenario.trainingPool.count)")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundColor(AppTheme.violet)
            }

            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack {
                    // Decision Region Shading (6x6 mini cells showing which side AI predicts!)
                    if let c0 = centroid0, let c1 = centroid1 {
                        Canvas { ctx, size in
                            let cols = 14
                            let rows = 10
                            let cw = size.width / CGFloat(cols)
                            let ch = size.height / CGFloat(rows)
                            for r in 0..<rows {
                                for c in 0..<cols {
                                    let fx = (Double(c) + 0.5) / Double(cols)
                                    let fy = 1.0 - (Double(r) + 0.5) / Double(rows)
                                    let pred = predictPoint(x: fx, y: fy, c0: c0, c1: c1)
                                    let col = pred == 0 ? Color(hex: scenario.class0ColorHex) : Color(hex: scenario.class1ColorHex)
                                    ctx.fill(
                                        Path(CGRect(x: CGFloat(c) * cw, y: CGFloat(r) * ch, width: cw + 0.5, height: ch + 0.5)),
                                        with: .color(col.opacity(0.16))
                                    )
                                }
                            }
                        }
                    } else {
                        Color(hex: 0xF8FAFC)
                    }

                    // Subtle grid lines
                    Path { p in
                        p.move(to: CGPoint(x: w / 2, y: 0))
                        p.addLine(to: CGPoint(x: w / 2, y: h))
                        p.move(to: CGPoint(x: 0, y: h / 2))
                        p.addLine(to: CGPoint(x: w, y: h / 2))
                    }
                    .stroke(Color(hex: 0xCBD5E1).opacity(0.7), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))

                    // Training samples plotted
                    ForEach(scenario.trainingPool) { item in
                        if let label = userLabels[item.id] {
                            let color = Color(hex: label == 0 ? scenario.class0ColorHex : scenario.class1ColorHex)
                            ZStack {
                                Circle()
                                    .fill(color)
                                    .frame(width: 28, height: 28)
                                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                                Text(item.emoji)
                                    .font(.system(size: 14))
                            }
                            .position(x: CGFloat(item.featureX) * w, y: CGFloat(1.0 - item.featureY) * h)
                        }
                    }

                    // Test samples plotted after running test
                    if hasTested {
                        ForEach(scenario.testSet) { item in
                            let pred = testPredictions[item.id] ?? 0
                            let correct = pred == item.trueClass
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white)
                                    .frame(width: 30, height: 30)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(correct ? AppTheme.green : AppTheme.coral, lineWidth: 2.5)
                                    )
                                Text(item.emoji)
                                    .font(.system(size: 14))
                            }
                            .position(x: CGFloat(item.featureX) * w, y: CGFloat(1.0 - item.featureY) * h)
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(AppTheme.border, lineWidth: 1.5))
            }
            .frame(height: 170)

            HStack {
                Text("↑ \(scenario.axisYLabel.value(lang))")
                Spacer()
                Text("→ \(scenario.axisXLabel.value(lang))")
            }
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundColor(AppTheme.textSecondary)
        }
        .planetCard(cornerRadius: 20, padding: 14)
    }

    // MARK: - Training Data Labeling

    private var trainingCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(lang == .zhHans ? "步骤 1：给训练样本贴标签（教比特认识规律）" : "Step 1: Label Training Examples")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(scenario.trainingPool) { item in
                    let picked = userLabels[item.id]
                    VStack(spacing: 6) {
                        HStack(spacing: 6) {
                            Text(item.emoji)
                                .font(.system(size: 24))
                            Text(item.name.value(lang))
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                        }

                        HStack(spacing: 6) {
                            labelButton(item: item, cls: 0, title: scenario.class0Name.value(lang), hex: scenario.class0ColorHex, isSelected: picked == 0)
                            labelButton(item: item, cls: 1, title: scenario.class1Name.value(lang), hex: scenario.class1ColorHex, isSelected: picked == 1)
                        }
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(hex: 0xF8FAFC))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(picked != nil ? Color(hex: picked == 0 ? scenario.class0ColorHex : scenario.class1ColorHex) : AppTheme.border, lineWidth: 1.5)
                            )
                    )
                }
            }
        }
        .planetCard(cornerRadius: 20, padding: 14)
    }

    private func labelButton(item: AISampleItem, cls: Int, title: String, hex: UInt, isSelected: Bool) -> some View {
        Button {
            SoundManager.shared.playBlockSnap()
            HapticsManager.shared.tap()
            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                userLabels[item.id] = cls
                hasTested = false
                rewardBanner = nil
            }
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .foregroundColor(isSelected ? .white : Color(hex: hex))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .padding(.horizontal, 4)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(isSelected ? Color(hex: hex) : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(Color(hex: hex).opacity(0.6), lineWidth: 1.2)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Testing Unseen Items

    private var testSectionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(lang == .zhHans ? "步骤 2：用 4 个没见过的新物品考考比特！" : "Step 2: Test Bit on 4 Brand-New Items!")
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            Button {
                runAITest()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "brain.head.profile")
                    Text(canTest
                         ? (lang == .zhHans ? "运行 AI 预测测试" : "Run AI Prediction Test")
                         : (lang == .zhHans ? "请先给两类样本各贴至少 1 个标签" : "Label at least 1 item of each class first"))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(
                fill: canTest ? AppTheme.violet : Color(hex: 0xCBD5E1),
                shadow: canTest ? AppTheme.violetDeep : Color(hex: 0x94A3B8)
            ))
            .disabled(!canTest)

            if hasTested {
                HStack {
                    Text(lang == .zhHans ? "AI 预测准确率：\(accuracyPercent)%" : "AI Accuracy: \(accuracyPercent)%")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(accuracyPercent >= 75 ? AppTheme.greenDeep : AppTheme.orangeDeep)
                    Spacer()
                    if let banner = rewardBanner {
                        Text(banner)
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.violet)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(AppTheme.violet.opacity(0.14)))
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(scenario.testSet) { item in
                        let pred = testPredictions[item.id] ?? 0
                        let correct = pred == item.trueClass
                        let predName = pred == 0 ? scenario.class0Name.value(lang) : scenario.class1Name.value(lang)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(item.emoji).font(.system(size: 22))
                                Text(item.name.value(lang))
                                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                                Spacer()
                                Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(correct ? AppTheme.green : AppTheme.coral)
                            }
                            Text((lang == .zhHans ? "比特判断：" : "Bit says: ") + predName)
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(correct ? AppTheme.greenDeep : AppTheme.coralDeep)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(correct ? Color(hex: 0xECFDF5) : Color(hex: 0xFEF2F2))
                        )
                    }
                }

                // Educational AI Takeaway
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(AppTheme.goldDeep)
                    Text(
                        accuracyPercent >= 75
                        ? (lang == .zhHans
                           ? "AI 原理揭秘：你提供的准确训练样本让比特算出了两类的中心点，从而画出「决策分界线」！即使遇到从未见过的新物品，它也能根据特征位置自动分类。"
                           : "AI Insight: Your clean training labels helped Bit compute class centroids and draw a decision boundary—letting it classify brand-new items accurately!")
                        : (lang == .zhHans
                           ? "发现了吗？如果训练标签贴错了（垃圾进、垃圾出），AI 学到的分界线就会偏掉！试着检查上面的训练样本标签再测一次吧！"
                           : "Notice that? Mislabeled or biased training data ('garbage in, garbage out') shifts the AI boundary! Fix your training labels and test again!")
                    )
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(hex: 0x854D0E))
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: 0xFEF9C3)))
            }
        }
        .planetCard(cornerRadius: 20, padding: 14)
    }

    // MARK: - Nearest-Centroid Classifier

    private func predictPoint(x: Double, y: Double, c0: CGPoint, c1: CGPoint) -> Int {
        let dx0 = x - Double(c0.x)
        let dy0 = y - Double(c0.y)
        let dx1 = x - Double(c1.x)
        let dy1 = y - Double(c1.y)
        let d0 = dx0 * dx0 + dy0 * dy0
        let d1 = dx1 * dx1 + dy1 * dy1
        return d0 <= d1 ? 0 : 1
    }

    private func runAITest() {
        guard let c0 = centroid0, let c1 = centroid1 else { return }
        var preds: [String: Int] = [:]
        var hits = 0
        for item in scenario.testSet {
            let p = predictPoint(x: item.featureX, y: item.featureY, c0: c0, c1: c1)
            preds[item.id] = p
            if p == item.trueClass { hits += 1 }
        }
        let pct = Int(round(Double(hits) / Double(max(1, scenario.testSet.count)) * 100.0))
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            testPredictions = preds
            accuracyPercent = pct
            hasTested = true
        }

        if pct >= 75 {
            let rew = store.recordAILabCompletion(scenarioId: scenario.id, accuracyPercent: pct)
            rewardBanner = "+\(rew.xpEarned) XP · +\(rew.coinsEarned) 🪙"
            SoundManager.shared.playVictory()
            HapticsManager.shared.success()
        } else {
            rewardBanner = nil
            SoundManager.shared.playError()
            HapticsManager.shared.error()
        }
    }

    private func resetLab() {
        userLabels = [:]
        hasTested = false
        testPredictions = [:]
        accuracyPercent = 0
        rewardBanner = nil
    }
}
