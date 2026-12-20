import SwiftUI

enum MainTab: Hashable {
    case map
    case sandbox
    case challenge
    case buddy
    case profile
}

struct ContentView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedTab: MainTab
    @State private var activeSession: CodeSessionMode? = nil
    @State private var showAILab: Bool = false
    @State private var showSprint: Bool = false
    private let demoSandbox: Bool

    init(initialTab: MainTab = .map, demoSandbox: Bool = false) {
        self._selectedTab = State(initialValue: initialTab)
        self.demoSandbox = demoSandbox
    }

    private var lang: AppLanguage { store.lang }

    var body: some View {
        Group {
            if !store.profile.hasCompletedOnboarding {
                OnboardingPlanetView()
            } else {
                TabView(selection: $selectedTab) {
                    MapTabView(
                        onStartSession: startSession,
                        onOpenAILab: { showAILab = true }
                    )
                    .tabItem {
                        Label(lang == .zhHans ? "闯关" : "Learn", systemImage: "map.fill")
                    }
                    .tag(MainTab.map)

                    SandboxTabView(loadDemoTemplate: demoSandbox)
                        .tabItem {
                            Label(lang == .zhHans ? "工坊" : "Studio", systemImage: "cube.fill")
                        }
                        .tag(MainTab.sandbox)

                    ChallengeTabView(
                        onStartSession: startSession,
                        onOpenAILab: { showAILab = true },
                        onOpenSprint: { showSprint = true }
                    )
                    .tabItem {
                        Label(lang == .zhHans ? "挑战" : "Arena", systemImage: "bolt.circle.fill")
                    }
                    .tag(MainTab.challenge)

                    BuddyTabView()
                        .tabItem {
                            Label(lang == .zhHans ? "比特" : "Bit", systemImage: "cpu.fill")
                        }
                        .tag(MainTab.buddy)

                    ProfileTabView()
                        .tabItem {
                            Label(lang == .zhHans ? "成长" : "Profile", systemImage: "chart.bar.fill")
                        }
                        .tag(MainTab.profile)
                }
                .tint(Color(hex: store.profile.selectedGrade.primaryHex))
                .fullScreenCover(item: $activeSession) { mode in
                    CodingSessionView(
                        mode: mode,
                        store: store,
                        onOpenAILab: { showAILab = true }
                    )
                    .id(mode.id)
                }
                .sheet(isPresented: $showAILab) {
                    AILabView(store: store)
                }
                .fullScreenCover(isPresented: $showSprint) {
                    ConceptSprintView(store: store)
                }
            }
        }
    }

    private func startSession(_ mode: CodeSessionMode) {
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        activeSession = mode
    }
}

/// First-launch welcome, nickname, and Grade 1–6 coding planet picker.
private struct OnboardingPlanetView: View {
    @EnvironmentObject private var store: AppStore
    @State private var nickname: String = ""
    @State private var pickedGrade: GradeLevel = .grade1

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0xE6F4FF), Color(hex: 0xF8FAFF)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    RobotMascotView(
                        stage: .blockBot,
                        headAccessory: .geekGlasses,
                        neckAccessory: .noneNeck,
                        mood: .cheering,
                        size: 128
                    )
                    .padding(.top, 16)

                    VStack(spacing: 6) {
                        Text("Welcome to CodePlanet")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Text("From icon blocks to Python & AI — code with Bit!")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Coder Nickname")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                        TextField("e.g. Leo, Mia (optional)", text: $nickname)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(AppTheme.border, lineWidth: 1.5))
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Pick Starting Grade (switch anytime)")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(GradeLevel.allCases) { grade in
                                let selected = pickedGrade == grade
                                Button {
                                    SoundManager.shared.playTap()
                                    HapticsManager.shared.tap()
                                    pickedGrade = grade
                                } label: {
                                    VStack(alignment: .leading, spacing: 5) {
                                        HStack {
                                            Image(systemName: grade.symbolName)
                                                .font(.system(size: 17, weight: .bold))
                                                .foregroundColor(selected ? .white : Color(hex: grade.primaryHex))
                                            Spacer()
                                            if selected {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(.white)
                                            }
                                        }
                                        Text(grade.title(.en))
                                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                                            .foregroundColor(selected ? .white : AppTheme.textPrimary)
                                        Text(grade.summary(.en))
                                            .font(.system(size: 11, weight: .medium, design: .rounded))
                                            .foregroundColor(selected ? .white.opacity(0.92) : AppTheme.textSecondary)
                                            .lineLimit(2)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .fill(selected ? Color(hex: grade.primaryHex) : Color.white)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                    .stroke(selected ? Color(hex: grade.deepHex) : AppTheme.border, lineWidth: 2)
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Button {
                        SoundManager.shared.playVictory()
                        HapticsManager.shared.success()
                        store.completeOnboarding(nickname: nickname, grade: pickedGrade, language: .en)
                    } label: {
                        HStack(spacing: 8) {
                            Text("Start \(pickedGrade.title(.en)) Adventure")
                            Image(systemName: "arrow.right.circle.fill")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ChunkyButtonStyle(
                        fill: Color(hex: pickedGrade.primaryHex),
                        shadow: Color(hex: pickedGrade.deepHex)
                    ))
                    .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
    }
}
