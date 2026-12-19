import Foundation

/// Curated, simulator-verified coding curriculum for Grades 1–6, Debug Camp, Daily Challenges, AI Mini-Lab, and CS Sprint.
enum LevelCatalog {
    // MARK: - Grid Parser

    static func parseGrid(_ lines: [String]) -> [[TileType]] {
        lines.map { line in
            line.map { ch in
                switch ch {
                case "#": return .wall
                case "~": return .water
                case "*": return .gem
                case "S": return .switchTile
                case "D": return .gate
                case "P": return .portal
                case "G": return .goal
                default: return .empty
                }
            }
        }
    }

    private static func makeLevel(
        id: String,
        grade: GradeLevel,
        unitId: String,
        stageIndex: Int,
        stageKind: StageKind,
        title: LText,
        conceptTag: LText,
        objective: LText,
        hint: LText,
        ascii: [String],
        start: (Int, Int) = (1, 1),
        dir: Direction = .right,
        allowed: [BlockKind],
        allowFunction: Bool = false,
        par: Int,
        starterMain: [CodeBlock] = [],
        starterFunc: [CodeBlock] = [],
        isDebug: Bool = false,
        isDaily: Bool = false,
        opensAILab: Bool = false
    ) -> CodingLevel {
        let grid = parseGrid(ascii)
        return CodingLevel(
            id: id,
            grade: grade,
            unitId: unitId,
            stageIndex: stageIndex,
            stageKind: stageKind,
            title: title,
            conceptTag: conceptTag,
            objective: objective,
            hint: hint,
            rows: grid.count,
            cols: grid.first?.count ?? 0,
            grid: grid,
            startPos: GridPos(row: start.0, col: start.1),
            startDir: dir,
            allowedBlocks: allowed,
            allowFunctionTab: allowFunction,
            parBlocks: par,
            starterMainBlocks: starterMain,
            starterFunctionBlocks: starterFunc,
            isDebugLevel: isDebug,
            isDailyChallenge: isDaily,
            opensAILab: opensAILab
        )
    }

    // MARK: - All 12 Units · 36 Campaign Levels

    static let allUnits: [PlanetUnit] = [
        // ==================== GRADE 1 ====================
        PlanetUnit(
            id: "g1_u1",
            grade: .grade1,
            unitIndex: 1,
            title: LText(zh: "方向小侦探", en: "Direction Explorer"),
            subtitle: LText(zh: "顺序执行 · 前进与左右转弯", en: "Sequences · Move & Turn"),
            iconName: "location.north.circle.fill",
            levels: [
                makeLevel(
                    id: "g1_u1_s1", grade: .grade1, unitId: "g1_u1", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "直线出发", en: "First Steps"),
                    conceptTag: LText(zh: "顺序执行", en: "Sequence"),
                    objective: LText(zh: "收集星晶，走到终点旗帜！", en: "Grab the crystal and reach the goal flag!"),
                    hint: LText(zh: "数一数前面有几格？连续放 3 个「前进」积木就可以啦！", en: "Count the tiles ahead! Snap 3 Move Forward blocks in a row."),
                    ascii: ["#####", "#..*G", "#####"],
                    allowed: [.moveForward],
                    par: 3
                ),
                makeLevel(
                    id: "g1_u1_s2", grade: .grade1, unitId: "g1_u1", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "右转拾星", en: "First Corner"),
                    conceptTag: LText(zh: "转向指令", en: "Turning"),
                    objective: LText(zh: "拿到角落里的星晶后向右转，抵达终点！", en: "Collect the corner gem, turn right, and reach the flag!"),
                    hint: LText(zh: "先前进 2 步拿到星晶，再放一个「右转」，接着再前进 2 步！", en: "Move forward twice, turn right, then move forward twice."),
                    ascii: ["#####", "#..*#", "###.#", "###G#", "#####"],
                    allowed: [.moveForward, .turnLeft, .turnRight],
                    par: 5
                ),
                makeLevel(
                    id: "g1_u1_s3", grade: .grade1, unitId: "g1_u1", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "绕开陨石", en: "Asteroid Detour"),
                    conceptTag: LText(zh: "路径规划", en: "Path Planning"),
                    objective: LText(zh: "绕过陨石障碍，收集全部 2 颗星晶并抵达终点！", en: "Steer around meteor walls and collect both gems!"),
                    hint: LText(zh: "前进 1 步 → 右转 → 前进 2 步 → 左转 → 前进 2 步。", en: "Move 1 → Turn Right → Move 2 → Turn Left → Move 2."),
                    ascii: ["#####", "#.*##", "##.##", "#..*G", "#####"],
                    allowed: [.moveForward, .turnLeft, .turnRight],
                    par: 7
                )
            ]
        ),
        PlanetUnit(
            id: "g1_u2",
            grade: .grade1,
            unitIndex: 2,
            title: LText(zh: "魔法跳跃与捉虫", en: "Magic Jump & First Bug"),
            subtitle: LText(zh: "跨越小河 · 认识什么是 Bug", en: "Leap Water · Spot Your First Bug"),
            iconName: "ant.circle.fill",
            levels: [
                makeLevel(
                    id: "g1_u2_s1", grade: .grade1, unitId: "g1_u2", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "飞跃小河", en: "Leap the Stream"),
                    conceptTag: LText(zh: "跳跃指令", en: "Jump Action"),
                    objective: LText(zh: "用「跳跃」跨过能量小河，拿下星晶直达终点！", en: "Use Jump to hop over the stream and grab the crystal!"),
                    hint: LText(zh: "「跳跃」一次能向前跨 2 格！先跳过去，再前进 2 步。", en: "Jump leaps 2 tiles forward! Jump once, then move forward twice."),
                    ascii: ["#######", "#.~.*G#", "#######"],
                    allowed: [.moveForward, .jump, .turnLeft, .turnRight],
                    par: 3
                ),
                makeLevel(
                    id: "g1_u2_s2", grade: .grade1, unitId: "g1_u2", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "捉虫小能手", en: "Spot the Bug"),
                    conceptTag: LText(zh: "调试 Debug", en: "Debugging"),
                    objective: LText(zh: "这段程序里藏着 1 只小 Bug！先运行看看哪里撞墙了，再修好它！", en: "There is 1 bug in the starter code! Run it to spot the crash, then fix it."),
                    hint: LText(zh: "第 3 块积木把「右转」写成「左转」啦！删掉左转换成右转，并用上移按钮放回中间。", en: "Block #3 turns Left instead of Right! Replace Turn Left with Turn Right."),
                    ascii: ["#####", "#.*.#", "###.#", "###G#", "#####"],
                    allowed: [.moveForward, .turnLeft, .turnRight],
                    par: 5,
                    starterMain: [
                        CodeBlock(kind: .moveForward),
                        CodeBlock(kind: .moveForward),
                        CodeBlock(kind: .turnLeft),
                        CodeBlock(kind: .moveForward),
                        CodeBlock(kind: .moveForward)
                    ],
                    isDebug: true
                ),
                makeLevel(
                    id: "g1_u2_s3", grade: .grade1, unitId: "g1_u2", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "星光花园试炼", en: "Starlight Garden Boss"),
                    conceptTag: LText(zh: "综合顺序", en: "Sequence Boss"),
                    objective: LText(zh: "集齐全部 3 颗星晶并跳过小河，冲向终点！", en: "Collect all 3 gems, jump the river, and finish!"),
                    hint: LText(zh: "前进 → 跳跃 → 右转 → 前进2步 → 右转 → 前进2步。", en: "Move → Jump → Right → Move 2 → Right → Move 2."),
                    ascii: ["######", "#.*~*#", "####.#", "##G*.#", "######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .jump],
                    par: 8
                )
            ]
        ),

        // ==================== GRADE 2 ====================
        PlanetUnit(
            id: "g2_u1",
            grade: .grade2,
            unitIndex: 1,
            title: LText(zh: "重复的力量", en: "Power of Repeat"),
            subtitle: LText(zh: "发现规律 · 用循环省下积木", en: "Find Patterns · Repeat Loops"),
            iconName: "repeat.circle.fill",
            levels: [
                makeLevel(
                    id: "g2_u1_s1", grade: .grade2, unitId: "g2_u1", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "循环跑道", en: "Repeat Runway"),
                    conceptTag: LText(zh: "计数循环", en: "Repeat Loop"),
                    objective: LText(zh: "只用 2 块积木（重复 4 次 + 前进）冲过长跑道！", en: "Clear the runway with just 2 blocks using Repeat 4!"),
                    hint: LText(zh: "先点「重复」积木，把次数调成 4，点中循环框内部，再放 1 个「前进」！", en: "Add a Repeat block, set count to 4, tap inside it, and put 1 Move Forward."),
                    ascii: ["#######", "#.*.*G#", "#######"],
                    allowed: [.moveForward, .repeatTimes],
                    par: 2
                ),
                makeLevel(
                    id: "g2_u1_s2", grade: .grade2, unitId: "g2_u1", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "阶梯摘星", en: "Staircase Stars"),
                    conceptTag: LText(zh: "重复模式", en: "Loop Pattern"),
                    objective: LText(zh: "找出台阶规律：把「前进→右转→前进→左转」放进重复 3 次里！", en: "Spot the stair pattern: repeat [Move, Right, Move, Left] 3 times!"),
                    hint: LText(zh: "每一级台阶动作完全相同：前进、右转、前进、左转，重复 3 次直达终点。", en: "Each stair is identical: Move, Turn Right, Move, Turn Left — repeat 3 times!"),
                    ascii: ["######", "#.*###", "##.*##", "###.*#", "####G#", "######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .repeatTimes],
                    par: 5
                ),
                makeLevel(
                    id: "g2_u1_s3", grade: .grade2, unitId: "g2_u1", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "方阵巡逻王", en: "Square Patrol Boss"),
                    conceptTag: LText(zh: "多步循环", en: "Multi-step Loop"),
                    objective: LText(zh: "沿着正方形三条边巡逻，每边 3 步加右转！", en: "Patrol 3 sides of the square: 3 steps + Turn Right in a Repeat 3!"),
                    hint: LText(zh: "放入「重复 3 次」，里面放：前进、前进、前进、右转！", en: "Put [Move, Move, Move, Turn Right] inside Repeat 3."),
                    ascii: ["######", "#..*.#", "#.##.#", "#.##.#", "#G*.*#", "######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .repeatTimes],
                    par: 5
                )
            ]
        ),
        PlanetUnit(
            id: "g2_u2",
            grade: .grade2,
            unitIndex: 2,
            title: LText(zh: "开关与激光门", en: "Switches & Laser Gates"),
            subtitle: LText(zh: "触发机关 · 修理循环计数 Bug", en: "Trigger Switches · Fix Loop Bugs"),
            iconName: "power.circle.fill",
            levels: [
                makeLevel(
                    id: "g2_u2_s1", grade: .grade2, unitId: "g2_u2", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "点亮机关", en: "Flip the Switch"),
                    conceptTag: LText(zh: "状态触发", en: "State & Switch"),
                    objective: LText(zh: "走到橙色开关上按「开关」打开激光门，再走过终点！", en: "Step on the orange switch, Toggle it to open the gate, then cross!"),
                    hint: LText(zh: "前进 1 步 → 切换开关 → 重复 3 次（前进）。", en: "Move 1 → Toggle Switch → Repeat 3 [Move]."),
                    ascii: ["#######", "#.S.DG#", "#######"],
                    allowed: [.moveForward, .toggleSwitch, .repeatTimes],
                    par: 4
                ),
                makeLevel(
                    id: "g2_u2_s2", grade: .grade2, unitId: "g2_u2", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "修理循环虫", en: "Fix the Off-by-One Bug"),
                    conceptTag: LText(zh: "边界调试", en: "Loop Debug"),
                    objective: LText(zh: "比特停在终点前面一格啦！把循环次数修正确吧！", en: "Bit stops 1 tile short! Fix the repeat count bug!"),
                    hint: LText(zh: "点一下重复积木上的「+」号，把 3 次改成 4 次就可以拿满三星！", en: "Tap '+' on the Repeat block to change 3 into 4."),
                    ascii: ["#######", "#.*.*G#", "#######"],
                    allowed: [.moveForward, .repeatTimes],
                    par: 2,
                    starterMain: [
                        CodeBlock(kind: .repeatTimes, repeatCount: 3, children: [CodeBlock(kind: .moveForward)])
                    ],
                    isDebug: true
                ),
                makeLevel(
                    id: "g2_u2_s3", grade: .grade2, unitId: "g2_u2", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "机关要塞试炼", en: "Switch Fortress Boss"),
                    conceptTag: LText(zh: "开关 + 跳跃", en: "Switch + Jump"),
                    objective: LText(zh: "先开开关、再跳小河拿星晶，最后穿过打开的激光门！", en: "Flip the switch, leap the water for the gem, then cross the open gate!"),
                    hint: LText(zh: "前进 → 开关 → 跳跃 → 右转 → 前进2步 → 左转 → 前进。", en: "Move → Toggle → Jump → Right → Move 2 → Left → Move."),
                    ascii: ["#######", "#.S~*##", "####.##", "####DG#", "#######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .jump, .toggleSwitch, .repeatTimes],
                    par: 8
                )
            ]
        ),

        // ==================== GRADE 3 ====================
        PlanetUnit(
            id: "g3_u1",
            grade: .grade3,
            unitIndex: 1,
            title: LText(zh: "智能传感器", en: "Smart Sensors"),
            subtitle: LText(zh: "如果 / 否则 · 让比特自己做判断", en: "If / Else · Robot Decisions"),
            iconName: "arrow.triangle.branch",
            levels: [
                makeLevel(
                    id: "g3_u1_s1", grade: .grade3, unitId: "g3_u1", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "遇墙自动转弯", en: "Auto-Turn Wall Sensor"),
                    conceptTag: LText(zh: "如果/否则", en: "If / Else"),
                    objective: LText(zh: "用「重复 6 次 + 如果前方有障碍则右转，否则前进」自动过弯！", en: "Use Repeat 6 with If Wall Ahead -> Turn Right, Else -> Move Forward!"),
                    hint: LText(zh: "先放「重复 6 次」，再在里面放「如果/否则（前方有障碍）」：是 → 右转，否 → 前进。", en: "Repeat 6 { If Wall Ahead { Turn Right } Else { Move Forward } }."),
                    ascii: ["######", "#..*.#", "####.#", "####G#", "######"],
                    allowed: [.moveForward, .turnRight, .repeatTimes, .ifElseCondition],
                    par: 4
                ),
                makeLevel(
                    id: "g3_u1_s2", grade: .grade3, unitId: "g3_u1", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "开关探测仪", en: "Switch Detector"),
                    conceptTag: LText(zh: "双传感器", en: "Dual Sensors"),
                    objective: LText(zh: "在循环中先判断「脚下有开关」就触发，再遇墙右转否则前进！", en: "Inside Repeat 6: check If On Switch -> Toggle, then If Wall Ahead -> Right else Move!"),
                    hint: LText(zh: "把条件点切换成「脚下有开关」，里面放「开关」；下方再接一个「如果前方有障碍」分支！", en: "Tap the condition pill to pick 'On Switch' -> Toggle, followed by Wall Ahead If/Else!"),
                    ascii: ["#######", "#..S.D#", "#####G#", "#######"],
                    allowed: [.moveForward, .turnRight, .toggleSwitch, .repeatTimes, .ifCondition, .ifElseCondition],
                    par: 6
                ),
                makeLevel(
                    id: "g3_u1_s3", grade: .grade3, unitId: "g3_u1", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "聪明巡逻兵", en: "Smart Patrol Boss"),
                    conceptTag: LText(zh: "自动寻路", en: "Auto-Navigation"),
                    objective: LText(zh: "只用 4 块积木（重复 8 次 + 如果/否则），让比特自动走完 U 形迷宫！", en: "Navigate the U-maze with only 4 blocks using Repeat 8 + If/Else!"),
                    hint: LText(zh: "重复 8 次里放「如果前方有障碍 → 右转，否则 → 前进」！", en: "Repeat 8 { If Wall Ahead { Turn Right } Else { Move } }!"),
                    ascii: ["#####", "#.*.#", "###.#", "#G*.#", "#####"],
                    allowed: [.moveForward, .turnRight, .turnLeft, .repeatTimes, .ifElseCondition],
                    par: 4
                )
            ]
        ),
        PlanetUnit(
            id: "g3_u2",
            grade: .grade3,
            unitIndex: 2,
            title: LText(zh: "分支与传送门", en: "Branches & Portals"),
            subtitle: LText(zh: "遇水起跳 · 量子传送门探险", en: "Water Sensor · Quantum Portals"),
            iconName: "hurricane",
            levels: [
                makeLevel(
                    id: "g3_u2_s1", grade: .grade3, unitId: "g3_u2", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "遇水自动起跳", en: "Smart River Jumper"),
                    conceptTag: LText(zh: "水感分支", en: "Water Sensor"),
                    objective: LText(zh: "把条件改成「前方有小河」：有河就跳，没河就走！", en: "Set condition to Water Ahead: Jump over water, otherwise Move Forward!"),
                    hint: LText(zh: "重复 3 次里放「如果前方有小河 → 跳跃，否则 → 前进」。", en: "Repeat 3 { If Water Ahead { Jump } Else { Move } }."),
                    ascii: ["########", "#.~.*~G#", "########"],
                    allowed: [.moveForward, .jump, .repeatTimes, .ifElseCondition],
                    par: 4
                ),
                makeLevel(
                    id: "g3_u2_s2", grade: .grade3, unitId: "g3_u2", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "传送门奇旅", en: "Portal Hop"),
                    conceptTag: LText(zh: "传送机制", en: "Teleportation"),
                    objective: LText(zh: "走进青色量子传送门瞬间跃迁到下层，开开关冲过激光门！", en: "Step into the cyan portal to warp downstairs, flip the switch, and finish!"),
                    hint: LText(zh: "走到传送门会自动传到另一端！继续向前 2 步踩开关并切换，再右转 1 步、左转 1 步。", en: "Portals warp automatically! Walk to portal (2 steps), then 2 more steps to Switch, Toggle, Right, Move, Left, Move."),
                    ascii: ["######", "#.*P##", "######", "#P.S##", "###DG#", "######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .toggleSwitch, .repeatTimes],
                    par: 9
                ),
                makeLevel(
                    id: "g3_u2_s3", grade: .grade3, unitId: "g3_u2", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "逻辑试炼塔", en: "Logic Tower Boss"),
                    conceptTag: LText(zh: "跳跃 + 传送 + 开关", en: "Jump + Portal + Switch"),
                    objective: LText(zh: "跳过小河直入传送门，集星晶、开开关、过激光门！", en: "Jump right into the portal, collect the gem, flip the switch, and cross the gate!"),
                    hint: LText(zh: "跳跃 → 前进 2 步 → 开关 → 右转 → 前进 → 左转 → 前进 2 步。", en: "Jump → Move 2 → Toggle → Right → Move → Left → Move 2."),
                    ascii: ["#######", "#.~P###", "#######", "#P*S###", "###.DG#", "#######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .jump, .toggleSwitch, .repeatTimes, .ifCondition],
                    par: 9
                )
            ]
        ),

        // ==================== GRADE 4 ====================
        PlanetUnit(
            id: "g4_u1",
            grade: .grade4,
            unitIndex: 1,
            title: LText(zh: "魔法函数 F1", en: "Magic Function F1"),
            subtitle: LText(zh: "封装重复组合 · 代码复用思想", en: "Define & Reuse Functions"),
            iconName: "wand.and.stars",
            levels: [
                makeLevel(
                    id: "g4_u1_s1", grade: .grade4, unitId: "g4_u1", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "打造双步函数", en: "Build a 2-Step Function"),
                    conceptTag: LText(zh: "定义函数", en: "Define F1"),
                    objective: LText(zh: "切换到「函数 F1」标签放 2 个前进，再在主程序里调用两次 F1！", en: "Put 2 Move blocks inside Function F1, then Call F1 twice in Main!"),
                    hint: LText(zh: "F1 里放 [前进, 前进]；主程序放 [调用 F1, 调用 F1, 右转, 前进]。", en: "F1: [Move, Move]. Main: [Call F1, Call F1, Turn Right, Move]."),
                    ascii: ["#######", "#.*.*.#", "#####G#", "#######"],
                    allowed: [.moveForward, .turnRight, .callFunction],
                    allowFunction: true,
                    par: 6
                ),
                makeLevel(
                    id: "g4_u1_s2", grade: .grade4, unitId: "g4_u1", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "双桥跃迁组", en: "Twin River Combo"),
                    conceptTag: LText(zh: "函数复用", en: "Function Reuse"),
                    objective: LText(zh: "把「跳跃 + 前进」打包进 F1，主程序调用两次就通关！", en: "Pack [Jump, Move] into F1 and call it twice!"),
                    hint: LText(zh: "F1: [跳跃, 前进]；主程序: [调用 F1, 调用 F1]，总共只需 4 块积木！", en: "F1: [Jump, Move]. Main: [Call F1, Call F1] — just 4 blocks total!"),
                    ascii: ["#########", "#.~*.~*G#", "#########"],
                    allowed: [.moveForward, .jump, .callFunction],
                    allowFunction: true,
                    par: 4
                ),
                makeLevel(
                    id: "g4_u1_s3", grade: .grade4, unitId: "g4_u1", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "三重螺旋工坊", en: "Triple Spiral Forge"),
                    conceptTag: LText(zh: "循环调用函数", en: "Loop + Function"),
                    objective: LText(zh: "在 F1 里写好「一条边（前进×3 + 右转）」，主程序用「重复 3 次」调用 F1！", en: "Define one edge in F1 [Move×3, Right], then Repeat 3 [Call F1]!"),
                    hint: LText(zh: "F1: [前进, 前进, 前进, 右转]；主程序: 重复 3 次 { 调用 F1 }。", en: "F1: [Move, Move, Move, Right]. Main: Repeat 3 { Call F1 }."),
                    ascii: ["######", "#..*.#", "####.#", "####.#", "#G*.*#", "######"],
                    allowed: [.moveForward, .turnRight, .repeatTimes, .callFunction],
                    allowFunction: true,
                    par: 6
                )
            ]
        ),
        PlanetUnit(
            id: "g4_u2",
            grade: .grade4,
            unitIndex: 2,
            title: LText(zh: "模块封装与除虫", en: "Modularity & Debugging"),
            subtitle: LText(zh: "改一处修全局 · 体会抽象威力", en: "Fix Once, Fix Everywhere"),
            iconName: "wrench.and.screwdriver.fill",
            levels: [
                makeLevel(
                    id: "g4_u2_s1", grade: .grade4, unitId: "g4_u2", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "直角跳板桥", en: "L-Bridge Pattern"),
                    conceptTag: LText(zh: "子任务分解", en: "Decomposition"),
                    objective: LText(zh: "横竖两条路都是「前进 + 跳跃」，用 F1 封装它！", en: "Both corridors are [Move, Jump] — wrap it in F1!"),
                    hint: LText(zh: "F1: [前进, 跳跃]；主程序: [调用 F1, 右转, 调用 F1]。", en: "F1: [Move, Jump]. Main: [Call F1, Right, Call F1]."),
                    ascii: ["######", "#.*~*#", "####*#", "####~#", "####G#", "######"],
                    allowed: [.moveForward, .turnRight, .jump, .callFunction],
                    allowFunction: true,
                    par: 5
                ),
                makeLevel(
                    id: "g4_u2_s2", grade: .grade4, unitId: "g4_u2", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "函数除虫大师", en: "Function Bug Fix"),
                    conceptTag: LText(zh: "函数调试", en: "Debug F1"),
                    objective: LText(zh: "主程序已经写好了，但函数 F1 里转错方向了！只改 F1 就能修好全部 3 次调用！", en: "Main is ready, but F1 turns the wrong way! Fix F1 once to fix all 3 calls!"),
                    hint: LText(zh: "点开「函数 F1」标签，把最后一个「左转」删掉，换成「右转」！", en: "Open the Function F1 tab and swap Turn Left for Turn Right!"),
                    ascii: ["######", "#..*.#", "####.#", "####.#", "#G*.*#", "######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .repeatTimes, .callFunction],
                    allowFunction: true,
                    par: 6,
                    starterMain: [
                        CodeBlock(kind: .repeatTimes, repeatCount: 3, children: [CodeBlock(kind: .callFunction)])
                    ],
                    starterFunc: [
                        CodeBlock(kind: .moveForward),
                        CodeBlock(kind: .moveForward),
                        CodeBlock(kind: .moveForward),
                        CodeBlock(kind: .turnLeft)
                    ],
                    isDebug: true
                ),
                makeLevel(
                    id: "g4_u2_s3", grade: .grade4, unitId: "g4_u2", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "工坊大架构师", en: "Factory Architect Boss"),
                    conceptTag: LText(zh: "综合函数", en: "Function Boss"),
                    objective: LText(zh: "把「前进 + 开关 + 跳跃」打包进 F1，连闯两座开关桥！", en: "Pack [Move, Toggle, Jump] into F1 and cross both switch bridges!"),
                    hint: LText(zh: "F1: [前进, 开关, 跳跃]；主程序: [调用 F1, 右转, 调用 F1, 左转, 前进, 前进]。", en: "F1: [Move, Toggle, Jump]. Main: [Call F1, Right, Call F1, Left, Move, Move]."),
                    ascii: ["########", "#.S~*###", "####S###", "####~###", "####.DG#", "########"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .jump, .toggleSwitch, .callFunction],
                    allowFunction: true,
                    par: 9
                )
            ]
        ),

        // ==================== GRADE 5 ====================
        PlanetUnit(
            id: "g5_u1",
            grade: .grade5,
            unitIndex: 1,
            title: LText(zh: "积木变 Python", en: "Blocks to Python"),
            subtitle: LText(zh: "While 循环 · 嵌套缩进 · 真代码双屏", en: "While Loops · Indentation · Python"),
            iconName: "chevron.left.forwardslash.chevron.right",
            levels: [
                makeLevel(
                    id: "g5_u1_s1", grade: .grade5, unitId: "g5_u1", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "直到终点 while", en: "While Not Goal"),
                    conceptTag: LText(zh: "while 循环", en: "While Loop"),
                    objective: LText(zh: "不用数格子！用 `while not bit.at_goal():` 一路直达终点！", en: "No counting needed! Use `while not bit.at_goal():` to cruise to the flag!"),
                    hint: LText(zh: "放 1 个「直到终点」积木，里面放 1 个「前进」，顺便观察右边实时生成的 Python 代码！", en: "Put 1 Move Forward inside While Not Goal and watch the live Python code!"),
                    ascii: ["#######", "#.*.*G#", "#######"],
                    allowed: [.moveForward, .whileNotGoal],
                    par: 2
                ),
                makeLevel(
                    id: "g5_u1_s2", grade: .grade5, unitId: "g5_u1", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "嵌套双循环", en: "Nested For Loops"),
                    conceptTag: LText(zh: "嵌套循环", en: "Nested Loops"),
                    objective: LText(zh: "只用 4 块积木：外层重复 3 次，内层「重复 3 次前进」再右转！", en: "Use nested loops (4 blocks): Repeat 3 { Repeat 3 { Move }, Turn Right }!"),
                    hint: LText(zh: "观察 Python 的两级缩进！外层 Repeat 3 里先放一个内层 Repeat 3（含前进），再放右转。", en: "Notice Python's double indentation! Outer Repeat 3 contains inner Repeat 3 (Move) + Turn Right."),
                    ascii: ["######", "#.*.*#", "####.#", "####*#", "#G*..#", "######"],
                    allowed: [.moveForward, .turnRight, .repeatTimes],
                    par: 4
                ),
                makeLevel(
                    id: "g5_u1_s3", grade: .grade5, unitId: "g5_u1", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "Python 螺旋迷宫", en: "Python Spiral Labyrinth"),
                    conceptTag: LText(zh: "while + if/else", en: "While + If/Else"),
                    objective: LText(zh: "用 `while` 搭配 `if is_wall_ahead()` 写出 4 块积木通用螺旋寻路算法！", en: "Write a 4-block spiral solver with `while` + `if is_wall_ahead()`!"),
                    hint: LText(zh: "直到终点 { 如果前方有障碍 → 右转，否则 → 前进 }，4 块积木走遍螺旋！", en: "While Not Goal { If Wall Ahead { Right } Else { Move } } — 4 blocks total!"),
                    ascii: ["######", "#..*.#", "##G#.#", "##*#.#", "##*.*#", "######"],
                    allowed: [.moveForward, .turnRight, .whileNotGoal, .ifElseCondition],
                    par: 4
                )
            ]
        ),
        PlanetUnit(
            id: "g5_u2",
            grade: .grade5,
            unitIndex: 2,
            title: LText(zh: "算法优化工坊", en: "Algorithm Optimization"),
            subtitle: LText(zh: "多重条件嵌套 · 代码查错 · 极简通关", en: "Nested Branching · Code Golf"),
            iconName: "cpu.fill",
            levels: [
                makeLevel(
                    id: "g5_u2_s1", grade: .grade5, unitId: "g5_u2", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "极简嵌套判断", en: "Nested If-Else Golf"),
                    conceptTag: LText(zh: "嵌套条件", en: "Nested If/Else"),
                    objective: LText(zh: "结合小河与墙壁判断：遇河跳，否则遇墙右转，否则前进！", en: "Combine sensors: If water -> Jump, Else if wall -> Right, Else -> Move!"),
                    hint: LText(zh: "在「如果前方有小河」的「否则」槽里，再嵌套一个「如果前方有障碍」积木！", en: "Tap the Else slot of Water Ahead and insert a Wall Ahead If/Else block!"),
                    ascii: ["#######", "#..~*.#", "#####*#", "#####G#", "#######"],
                    allowed: [.moveForward, .turnRight, .jump, .whileNotGoal, .ifElseCondition],
                    par: 6
                ),
                makeLevel(
                    id: "g5_u2_s2", grade: .grade5, unitId: "g5_u2", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "Python 代码捉虫", en: "Python Code Debug"),
                    conceptTag: LText(zh: "死循环修复", en: "Fix Infinite Loop"),
                    objective: LText(zh: "对照 Python 代码找出让机器人撞墙/死循环的错误并修复它！", en: "Inspect the live Python code to spot why Bit loops forever and fix it!"),
                    hint: LText(zh: "看代码第 3 行：`bit.turn_left()` 转反了！换成 `bit.turn_right()`（右转）。", en: "Check line 3: `bit.turn_left()` turns the wrong way! Swap it to `bit.turn_right()`."),
                    ascii: ["######", "#.*..#", "####.#", "#G*..#", "######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .whileNotGoal, .ifElseCondition],
                    par: 4,
                    starterMain: [
                        CodeBlock(kind: .whileNotGoal, children: [
                            CodeBlock(kind: .ifElseCondition, condition: .wallAhead,
                                      children: [CodeBlock(kind: .turnLeft)],
                                      elseChildren: [CodeBlock(kind: .moveForward)])
                        ])
                    ],
                    isDebug: true
                ),
                makeLevel(
                    id: "g5_u2_s3", grade: .grade5, unitId: "g5_u2", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "算法星门试炼", en: "Algorithm Star Gate"),
                    conceptTag: LText(zh: "通用导航算法", en: "General Algorithm"),
                    objective: LText(zh: "一套算法打通跳跃、传送门、开关与激光门！", en: "One unified algorithm for Jump, Portal, Switch, and Laser Gate!"),
                    hint: LText(zh: "直到终点里先放「如果脚下有开关 → 开关」，下面接「遇河跳 / 遇墙右转 / 否则前进」。", en: "Inside While: If On Switch -> Toggle, then Water->Jump / Wall->Right / Move."),
                    ascii: ["#######", "#.~P###", "#######", "#P.S.D#", "#####.#", "###G*.#", "#######"],
                    allowed: [.moveForward, .turnRight, .jump, .toggleSwitch, .whileNotGoal, .ifCondition, .ifElseCondition],
                    par: 8
                )
            ]
        ),

        // ==================== GRADE 6 ====================
        PlanetUnit(
            id: "g6_u1",
            grade: .grade6,
            unitIndex: 1,
            title: LText(zh: "自主智能体算法", en: "Autonomous Agent Logic"),
            subtitle: LText(zh: "像自动驾驶一样感知环境并决策", en: "Sense-Think-Act Robotics"),
            iconName: "brain.head.profile",
            levels: [
                makeLevel(
                    id: "g6_u1_s1", grade: .grade6, unitId: "g6_u1", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "避障自动驾驶", en: "Self-Driving Bot"),
                    conceptTag: LText(zh: "感知-决策", en: "Sense & Act"),
                    objective: LText(zh: "编写自主避障循环，自动跨过两条能量河并顺时针抵达终点！", en: "Code an autonomous loop to clear both rivers and steer clockwise to the flag!"),
                    hint: LText(zh: "直到终点 { 如果有小河 → 跳跃，否则(如果有障碍 → 右转，否则 → 前进) }。", en: "While { If Water -> Jump Else { If Wall -> Right Else Move } }."),
                    ascii: ["#######", "#..~*.#", "#####.#", "#G*.~.#", "#######"],
                    allowed: [.moveForward, .turnRight, .jump, .whileNotGoal, .ifElseCondition],
                    par: 6
                ),
                makeLevel(
                    id: "g6_u1_s2", grade: .grade6, unitId: "g6_u1", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "智能分拣回路", en: "Smart Sorting Loop"),
                    conceptTag: LText(zh: "事件响应", en: "Event Handling"),
                    objective: LText(zh: "一边沿回廊巡检，一边自动检测并开启机关，收集全部 3 颗星晶！", en: "Patrol the corridor, auto-trigger the switch, and collect all 3 crystals!"),
                    hint: LText(zh: "直到终点 { 如果脚下有开关 → 开关；如果前方有障碍 → 右转，否则 → 前进 }。", en: "While { If On Switch -> Toggle; If Wall Ahead -> Right Else Move }."),
                    ascii: ["#######", "#.*S..#", "##G##.#", "##.##.#", "##*D.*#", "#######"],
                    allowed: [.moveForward, .turnRight, .toggleSwitch, .whileNotGoal, .ifCondition, .ifElseCondition],
                    par: 6
                ),
                makeLevel(
                    id: "g6_u1_s3", grade: .grade6, unitId: "g6_u1", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "AI 导航核心", en: "Autonomous Core Boss"),
                    conceptTag: LText(zh: "全感知策略", en: "Full Autonomy"),
                    objective: LText(zh: "仅凭 8 块积木的智能策略，自主征服双河 + 开关 + 传送门 + 激光门！", en: "Conquer rivers, switch, portal, and gate with one 8-block autonomous policy!"),
                    hint: LText(zh: "把开关检测、小河跳跃与墙壁右转组合进同一个 `while` 主循环里！", en: "Combine On-Switch, Water-Ahead, and Wall-Ahead sensors in one While loop!"),
                    ascii: ["#######", "#.~S.P#", "#######", "#P.~*D#", "#####.#", "###G*.#", "#######"],
                    allowed: [.moveForward, .turnRight, .jump, .toggleSwitch, .whileNotGoal, .ifCondition, .ifElseCondition],
                    par: 8
                )
            ]
        ),
        PlanetUnit(
            id: "g6_u2",
            grade: .grade6,
            unitIndex: 2,
            title: LText(zh: "AI 启蒙与毕业大考", en: "AI Lab & Graduation"),
            subtitle: LText(zh: "规则 vs 机器学习 · 任务拆解 · 毕业试炼", en: "Rules vs ML · Task Decomposition"),
            iconName: "sparkles",
            levels: [
                makeLevel(
                    id: "g6_u2_s1", grade: .grade6, unitId: "g6_u2", stageIndex: 0, stageKind: .explore,
                    title: LText(zh: "AI 数据采集站", en: "AI Data Collector"),
                    conceptTag: LText(zh: "AI 数据巡检", en: "AI Data Loop"),
                    objective: LText(zh: "收集 4 份星晶训练样本并开启数据门！（通关后还可体验「AI 训练实验室」）", en: "Gather 4 training crystals and unlock the data gate! (Includes AI Lab shortcut!)"),
                    hint: LText(zh: "用「直到终点 + 如果脚下有开关 + 遇墙右转否则前进」即可一次扫完 4 份样本！", en: "While { If On Switch -> Toggle; If Wall -> Right Else Move }."),
                    ascii: ["#######", "#.*.*.#", "#####.#", "#G###S#", "#.###.#", "#*.D.*#", "#######"],
                    allowed: [.moveForward, .turnRight, .toggleSwitch, .whileNotGoal, .ifCondition, .ifElseCondition],
                    par: 6,
                    opensAILab: true
                ),
                makeLevel(
                    id: "g6_u2_s2", grade: .grade6, unitId: "g6_u2", stageIndex: 1, stageKind: .challenge,
                    title: LText(zh: "任务拆解大师", en: "Task Decomposition"),
                    conceptTag: LText(zh: "Prompt 拆解", en: "Structured F1"),
                    objective: LText(zh: "像给 AI 写分步指令一样，用函数 F1 封装「检查开关→前进→遇河跳否则走」！", en: "Just like structured AI prompts, wrap [Check Switch, Move, Jump-or-Move] in F1!"),
                    hint: LText(zh: "F1: [如果脚下有开关→开关, 前进, 如果前方有小河→跳跃 否则→前进]；主程序: [F1, 右转, F1, 左转, 前进, 前进]。", en: "F1: [If Switch->Toggle, Move, If Water->Jump Else Move]. Main: [F1, Right, F1, Left, Move, Move]."),
                    ascii: ["#######", "#..~S##", "####.##", "####~##", "####*DG", "#######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .jump, .toggleSwitch, .ifCondition, .ifElseCondition, .callFunction],
                    allowFunction: true,
                    par: 12
                ),
                makeLevel(
                    id: "g6_u2_s3", grade: .grade6, unitId: "g6_u2", stageIndex: 2, stageKind: .boss,
                    title: LText(zh: "银河编程毕业考", en: "Galaxy Graduation Boss"),
                    conceptTag: LText(zh: "小学毕业大考", en: "Mastery Boss"),
                    objective: LText(zh: "终极毕业挑战！综合运用循环、多传感器与状态控制，拿下银河徽章！", en: "Final Boss! Unite loops, multi-sensors, portals & gates to graduate!"),
                    hint: LText(zh: "还是经典的 8 块积木全能智能体：先查开关，再查小河跳跃，最后遇墙右转否则前进！", en: "Classic 8-block universal agent: Check Switch → Water Jump → Wall Right → Move!"),
                    ascii: ["#######", "#.*~SP#", "#######", "#P.*~.#", "#####.#", "##G*D.#", "#######"],
                    allowed: [.moveForward, .turnLeft, .turnRight, .jump, .toggleSwitch, .whileNotGoal, .ifCondition, .ifElseCondition, .callFunction],
                    allowFunction: true,
                    par: 8
                )
            ]
        )
    ]

    static var allLevels: [CodingLevel] {
        allUnits.flatMap { $0.levels }
    }

    static func units(for grade: GradeLevel) -> [PlanetUnit] {
        allUnits.filter { $0.grade == grade }
    }

    static func levels(for grade: GradeLevel) -> [CodingLevel] {
        units(for: grade).flatMap { $0.levels }
    }

    // MARK: - 6 Dedicated Debug Bug-Hunter Camp Challenges

    static let debugChallenges: [CodingLevel] = [
        makeLevel(
            id: "dbg_1", grade: .grade1, unitId: "debug", stageIndex: 0, stageKind: .explore,
            title: LText(zh: "Bug #1 · 转弯反了", en: "Bug #1 · Wrong Turn"),
            conceptTag: LText(zh: "入门捉虫", en: "Easy Debug"),
            objective: LText(zh: "比特撞上陨石墙啦！找出转错方向的积木并修正。", en: "Bit crashes into the wall! Find and fix the wrong turn."),
            hint: LText(zh: "把「左转」替换成「右转」。", en: "Replace Turn Left with Turn Right."),
            ascii: ["######", "#..*.#", "####.#", "####G#", "######"],
            allowed: [.moveForward, .turnLeft, .turnRight],
            par: 6,
            starterMain: [
                CodeBlock(kind: .moveForward), CodeBlock(kind: .moveForward), CodeBlock(kind: .moveForward),
                CodeBlock(kind: .turnLeft),
                CodeBlock(kind: .moveForward), CodeBlock(kind: .moveForward)
            ],
            isDebug: true
        ),
        makeLevel(
            id: "dbg_2", grade: .grade2, unitId: "debug", stageIndex: 1, stageKind: .explore,
            title: LText(zh: "Bug #2 · 循环少两次", en: "Bug #2 · Short Loop"),
            conceptTag: LText(zh: "循环计数", en: "Loop Count"),
            objective: LText(zh: "比特走了一半就停下来了，调整循环次数直达终点！", en: "Bit stops halfway! Adjust the Repeat count."),
            hint: LText(zh: "把重复次数从 2 调到 4。", en: "Increase Repeat from 2 to 4."),
            ascii: ["#######", "#.*.*G#", "#######"],
            allowed: [.moveForward, .repeatTimes],
            par: 2,
            starterMain: [CodeBlock(kind: .repeatTimes, repeatCount: 2, children: [CodeBlock(kind: .moveForward)])],
            isDebug: true
        ),
        makeLevel(
            id: "dbg_3", grade: .grade2, unitId: "debug", stageIndex: 2, stageKind: .challenge,
            title: LText(zh: "Bug #3 · 掉进小河啦", en: "Bug #3 · River Splash"),
            conceptTag: LText(zh: "动作选错", en: "Action Fix"),
            objective: LText(zh: "第一步就掉进水里了！把错误的前进换成跳跃吧！", en: "Splash on step 1! Swap the wrong Move for a Jump."),
            hint: LText(zh: "把第 1 块「前进」删掉，换成「跳跃」并移到最前面。", en: "Replace the first Move Forward with Jump."),
            ascii: ["########", "#.~.*~G#", "########"],
            allowed: [.moveForward, .jump],
            par: 3,
            starterMain: [CodeBlock(kind: .moveForward), CodeBlock(kind: .moveForward), CodeBlock(kind: .jump)],
            isDebug: true
        ),
        makeLevel(
            id: "dbg_4", grade: .grade3, unitId: "debug", stageIndex: 3, stageKind: .challenge,
            title: LText(zh: "Bug #4 · 忘了开开关", en: "Bug #4 · Forgot Switch"),
            conceptTag: LText(zh: "漏写指令", en: "Missing Step"),
            objective: LText(zh: "比特踩过了开关但没按下去，被激光门挡住啦！", en: "Bit walked over the switch without toggling it!"),
            hint: LText(zh: "在第一个「前进」和「重复」之间插入一块「切换开关」。", en: "Insert a Toggle Switch between the first Move and Repeat."),
            ascii: ["#######", "#.S.DG#", "#######"],
            allowed: [.moveForward, .toggleSwitch, .repeatTimes],
            par: 4,
            starterMain: [
                CodeBlock(kind: .moveForward),
                CodeBlock(kind: .repeatTimes, repeatCount: 3, children: [CodeBlock(kind: .moveForward)])
            ],
            isDebug: true
        ),
        makeLevel(
            id: "dbg_5", grade: .grade5, unitId: "debug", stageIndex: 4, stageKind: .boss,
            title: LText(zh: "Bug #5 · 死循环危机", en: "Bug #5 · Infinite Loop"),
            conceptTag: LText(zh: "逻辑除虫", en: "While Debug"),
            objective: LText(zh: "查看 Python 代码，找出为什么 `while` 循环永远停不下来！", en: "Check the Python code to fix the infinite loop!"),
            hint: LText(zh: "遇墙应该右转，把条件里的左转改为右转！", en: "Change Turn Left inside If Wall Ahead to Turn Right!"),
            ascii: ["######", "#..*.#", "####.#", "#G*..#", "######"],
            allowed: [.moveForward, .turnLeft, .turnRight, .whileNotGoal, .ifElseCondition],
            par: 4,
            starterMain: [
                CodeBlock(kind: .whileNotGoal, children: [
                    CodeBlock(kind: .ifElseCondition, condition: .wallAhead,
                              children: [CodeBlock(kind: .turnLeft)],
                              elseChildren: [CodeBlock(kind: .moveForward)])
                ])
            ],
            isDebug: true
        ),
        makeLevel(
            id: "dbg_6", grade: .grade4, unitId: "debug", stageIndex: 5, stageKind: .boss,
            title: LText(zh: "Bug #6 · 双重故障", en: "Bug #6 · Double Fault"),
            conceptTag: LText(zh: "主程序 + F1", en: "Main + F1"),
            objective: LText(zh: "主程序转错了方向，而且函数 F1 里忘了跳跃！两处都要修好哦！", en: "Two bugs: Main turns the wrong way AND F1 forgets to Jump!"),
            hint: LText(zh: "主程序把左转改右转；函数 F1 里把第二个前进改成跳跃！", en: "Main: Left → Right. Function F1: second Move → Jump!"),
            ascii: ["######", "#.*~*#", "####*#", "####~#", "####G#", "######"],
            allowed: [.moveForward, .turnLeft, .turnRight, .jump, .callFunction],
            allowFunction: true,
            par: 5,
            starterMain: [CodeBlock(kind: .callFunction), CodeBlock(kind: .turnLeft), CodeBlock(kind: .callFunction)],
            starterFunc: [CodeBlock(kind: .moveForward), CodeBlock(kind: .moveForward)],
            isDebug: true
        )
    ]

    // MARK: - Daily Algorithmic Challenge (Date-Seeded Deterministic Pool)

    static let dailyPool: [CodingLevel] = [
        makeLevel(
            id: "daily_0", grade: .grade5, unitId: "daily", stageIndex: 0, stageKind: .challenge,
            title: LText(zh: "今日挑战 · 星河跳跃", en: "Daily · Starlight Leap"),
            conceptTag: LText(zh: "每日一题", en: "Daily"),
            objective: LText(zh: "收集 3 颗星晶并跳过能量河，抵达终点！", en: "Collect 3 gems, jump the stream, and reach the flag!"),
            hint: LText(zh: "试试 `while` + 遇河跳 + 遇墙右转否则前进！", en: "Try While + Water Jump + Wall Right / Move!"),
            ascii: ["#######", "#.*~*.#", "#####.#", "###G*.#", "#######"],
            allowed: BlockKind.allCases, allowFunction: true, par: 6, isDaily: true
        ),
        makeLevel(
            id: "daily_1", grade: .grade4, unitId: "daily", stageIndex: 1, stageKind: .challenge,
            title: LText(zh: "今日挑战 · 激光走廊", en: "Daily · Laser Hall"),
            conceptTag: LText(zh: "每日一题", en: "Daily"),
            objective: LText(zh: "启动开关、收集 2 颗星晶并穿过激光门！", en: "Flip the switch, grab 2 gems, and clear the gate!"),
            hint: LText(zh: "在循环里加上「如果脚下有开关 → 开关」。", en: "Add If On Switch -> Toggle inside your loop."),
            ascii: ["#######", "#.S.*.#", "#####.#", "##G*D.#", "#######"],
            allowed: BlockKind.allCases, allowFunction: true, par: 6, isDaily: true
        ),
        makeLevel(
            id: "daily_2", grade: .grade3, unitId: "daily", stageIndex: 2, stageKind: .challenge,
            title: LText(zh: "今日挑战 · 阶梯寻星", en: "Daily · Staircase Run"),
            conceptTag: LText(zh: "每日一题", en: "Daily"),
            objective: LText(zh: "发现阶梯循环规律，用 5 块积木拿下三星！", en: "Spot the staircase loop pattern to score 3 stars in 5 blocks!"),
            hint: LText(zh: "重复 3 次 { 前进, 右转, 前进, 左转 }。", en: "Repeat 3 { Move, Right, Move, Left }."),
            ascii: ["######", "#.*###", "##.*##", "###.*#", "####G#", "######"],
            allowed: BlockKind.allCases, allowFunction: true, par: 5, isDaily: true
        ),
        makeLevel(
            id: "daily_3", grade: .grade6, unitId: "daily", stageIndex: 3, stageKind: .boss,
            title: LText(zh: "今日挑战 · 跃迁机关", en: "Daily · Quantum Switch"),
            conceptTag: LText(zh: "每日一题", en: "Daily"),
            objective: LText(zh: "跳跃进入传送门，开启机关穿过激光门抵达终点！", en: "Jump into the portal, flip the switch, and cross the laser gate!"),
            hint: LText(zh: "经典三合一循环：查开关 + 遇河跳 + 遇墙右转否则前进。", en: "Classic 3-in-1 loop: Switch + Water Jump + Wall Right / Move."),
            ascii: ["#######", "#.*~P##", "#######", "#P*S.D#", "#####G#", "#######"],
            allowed: BlockKind.allCases, allowFunction: true, par: 8, isDaily: true
        ),
        makeLevel(
            id: "daily_4", grade: .grade5, unitId: "daily", stageIndex: 4, stageKind: .boss,
            title: LText(zh: "今日挑战 · 黄金螺旋", en: "Daily · Golden Spiral"),
            conceptTag: LText(zh: "每日一题", en: "Daily"),
            objective: LText(zh: "用不超过 4 块积木集齐螺旋里的全部 4 颗星晶！", en: "Collect all 4 gems in the spiral using at most 4 blocks!"),
            hint: LText(zh: "直到终点 { 如果前方有障碍 → 右转，否则 → 前进 }。", en: "While Not Goal { If Wall Ahead -> Right Else Move }."),
            ascii: ["######", "#..*.#", "##G#.#", "##*#.#", "##*.*#", "######"],
            allowed: BlockKind.allCases, allowFunction: true, par: 4, isDaily: true
        ),
        makeLevel(
            id: "daily_5", grade: .grade4, unitId: "daily", stageIndex: 5, stageKind: .challenge,
            title: LText(zh: "今日挑战 · 双河奔袭", en: "Daily · Twin Streams"),
            conceptTag: LText(zh: "每日一题", en: "Daily"),
            objective: LText(zh: "跨越两条小河并在角落转弯直达终点！", en: "Leap two rivers and round the corner to the flag!"),
            hint: LText(zh: "直到终点 { 遇河跳，否则遇墙右转，否则前进 }。", en: "While { Water -> Jump, Else Wall -> Right, Else Move }."),
            ascii: ["########", "#.~*.~*#", "######.#", "######G#", "########"],
            allowed: BlockKind.allCases, allowFunction: true, par: 6, isDaily: true
        ),
        makeLevel(
            id: "daily_6", grade: .grade6, unitId: "daily", stageIndex: 6, stageKind: .boss,
            title: LText(zh: "今日挑战 · 星际闯关", en: "Daily · Galactic Trial"),
            conceptTag: LText(zh: "每日一题", en: "Daily"),
            objective: LText(zh: "跳过小河开开关，穿过激光门集齐星晶！", en: "Jump the stream, toggle the switch, cross the gate, and grab the gems!"),
            hint: LText(zh: "三传感器全能循环一次搞定！", en: "One multi-sensor While loop solves it cleanly!"),
            ascii: ["#######", "#.~S.D#", "#####*#", "###G*.#", "#######"],
            allowed: BlockKind.allCases, allowFunction: true, par: 8, isDaily: true
        )
    ]

    static func dailyChallenge(for dateKey: String) -> CodingLevel {
        var hash = 5381
        for byte in dateKey.utf8 {
            hash = ((hash << 5) &+ hash) &+ Int(byte)
        }
        let idx = abs(hash) % dailyPool.count
        return dailyPool[idx]
    }

    // MARK: - AI Mini-Lab Scenarios (Interactive 2026 AI Classifier Training)

    static let aiScenarios: [AILabScenario] = [
        AILabScenario(
            id: "ai_recycle",
            title: LText(zh: "环保垃圾分拣 AI", en: "Eco-Sorting AI"),
            subtitle: LText(zh: "教比特区分「可回收物」与「厨余垃圾」，观察 AI 如何画分界线！", en: "Teach Bit to tell Recyclables from Compost and watch the decision boundary form!"),
            class0Name: LText(zh: "可回收物", en: "Recyclable"),
            class1Name: LText(zh: "厨余垃圾", en: "Compost"),
            class0ColorHex: 0x2589FF,
            class1ColorHex: 0x22C55E,
            axisXLabel: LText(zh: "硬度（软 → 硬）", en: "Hardness (Soft → Hard)"),
            axisYLabel: LText(zh: "干燥度（湿 → 干）", en: "Dryness (Wet → Dry)"),
            trainingPool: [
                AISampleItem(id: "r1", emoji: "🥤", name: LText(zh: "塑料瓶", en: "Plastic Bottle"), featureX: 0.80, featureY: 0.85, trueClass: 0),
                AISampleItem(id: "r2", emoji: "🥫", name: LText(zh: "易拉罐", en: "Soda Can"), featureX: 0.92, featureY: 0.78, trueClass: 0),
                AISampleItem(id: "r3", emoji: "📦", name: LText(zh: "旧纸箱", en: "Cardboard Box"), featureX: 0.65, featureY: 0.90, trueClass: 0),
                AISampleItem(id: "r4", emoji: "🍌", name: LText(zh: "香蕉皮", en: "Banana Peel"), featureX: 0.18, featureY: 0.22, trueClass: 1),
                AISampleItem(id: "r5", emoji: "🍎", name: LText(zh: "苹果核", en: "Apple Core"), featureX: 0.28, featureY: 0.16, trueClass: 1),
                AISampleItem(id: "r6", emoji: "🥬", name: LText(zh: "菜叶子", en: "Veggie Leaf"), featureX: 0.14, featureY: 0.30, trueClass: 1)
            ],
            testSet: [
                AISampleItem(id: "rt1", emoji: "🫙", name: LText(zh: "玻璃罐", en: "Glass Jar"), featureX: 0.90, featureY: 0.88, trueClass: 0),
                AISampleItem(id: "rt2", emoji: "🍉", name: LText(zh: "西瓜皮", en: "Melon Rind"), featureX: 0.25, featureY: 0.12, trueClass: 1),
                AISampleItem(id: "rt3", emoji: "📰", name: LText(zh: "旧报纸", en: "Newspaper"), featureX: 0.60, featureY: 0.94, trueClass: 0),
                AISampleItem(id: "rt4", emoji: "🍞", name: LText(zh: "剩面包", en: "Bread Crust"), featureX: 0.20, featureY: 0.36, trueClass: 1)
            ]
        ),
        AILabScenario(
            id: "ai_space_rocks",
            title: LText(zh: "太空矿石探测 AI", en: "Space Mineral AI"),
            subtitle: LText(zh: "训练比特识别珍贵的「能量水晶」与普通的「灰陨石」！", en: "Train Bit to distinguish precious Energy Crystals from plain Meteor Rocks!"),
            class0Name: LText(zh: "能量水晶", en: "Energy Crystal"),
            class1Name: LText(zh: "普通陨石", en: "Plain Rock"),
            class0ColorHex: 0x8B5CF6,
            class1ColorHex: 0xF59E0B,
            axisXLabel: LText(zh: "发光度（暗 → 亮）", en: "Glow (Dim → Bright)"),
            axisYLabel: LText(zh: "透明度（浊 → 透）", en: "Clarity (Opaque → Clear)"),
            trainingPool: [
                AISampleItem(id: "m1", emoji: "💎", name: LText(zh: "蓝星钻", en: "Star Diamond"), featureX: 0.88, featureY: 0.90, trueClass: 0),
                AISampleItem(id: "m2", emoji: "🔮", name: LText(zh: "紫晶球", en: "Violet Orb"), featureX: 0.76, featureY: 0.78, trueClass: 0),
                AISampleItem(id: "m3", emoji: "✨", name: LText(zh: "光棱石", en: "Prism Shard"), featureX: 0.84, featureY: 0.70, trueClass: 0),
                AISampleItem(id: "m4", emoji: "🪨", name: LText(zh: "灰岩块", en: "Gray Boulder"), featureX: 0.16, featureY: 0.14, trueClass: 1),
                AISampleItem(id: "m5", emoji: "☄️", name: LText(zh: "焦铁石", en: "Charred Rock"), featureX: 0.28, featureY: 0.22, trueClass: 1),
                AISampleItem(id: "m6", emoji: "🧱", name: LText(zh: "红土块", en: "Red Clay"), featureX: 0.22, featureY: 0.32, trueClass: 1)
            ],
            testSet: [
                AISampleItem(id: "mt1", emoji: "💠", name: LText(zh: "冰晶石", en: "Ice Crystal"), featureX: 0.82, featureY: 0.85, trueClass: 0),
                AISampleItem(id: "mt2", emoji: "🌑", name: LText(zh: "月尘石", en: "Moon Dust"), featureX: 0.18, featureY: 0.20, trueClass: 1),
                AISampleItem(id: "mt3", emoji: "🌟", name: LText(zh: "星核石", en: "Star Core"), featureX: 0.94, featureY: 0.74, trueClass: 0),
                AISampleItem(id: "mt4", emoji: "⛰️", name: LText(zh: "玄武岩", en: "Basalt"), featureX: 0.30, featureY: 0.16, trueClass: 1)
            ]
        ),
        AILabScenario(
            id: "ai_fruit",
            title: LText(zh: "农场成熟果园 AI", en: "Smart Farm Ripeness AI"),
            subtitle: LText(zh: "帮果农训练比特分辨「香甜熟果」与「青涩未熟果」！", en: "Help Bit classify Sweet Ripe Fruit vs Unripe Green Fruit!"),
            class0Name: LText(zh: "香甜熟果", en: "Ripe & Sweet"),
            class1Name: LText(zh: "青涩未熟", en: "Unripe"),
            class0ColorHex: 0xEF4444,
            class1ColorHex: 0x14B8A6,
            axisXLabel: LText(zh: "甜度香气（淡 → 浓）", en: "Sweetness (Mild → Sweet)"),
            axisYLabel: LText(zh: "色泽暖度（青 → 红黄）", en: "Warm Color (Green → Warm)"),
            trainingPool: [
                AISampleItem(id: "f1", emoji: "🍓", name: LText(zh: "红草莓", en: "Red Strawberry"), featureX: 0.86, featureY: 0.90, trueClass: 0),
                AISampleItem(id: "f2", emoji: "🍑", name: LText(zh: "水蜜桃", en: "Ripe Peach"), featureX: 0.78, featureY: 0.82, trueClass: 0),
                AISampleItem(id: "f3", emoji: "🥭", name: LText(zh: "金芒果", en: "Gold Mango"), featureX: 0.84, featureY: 0.75, trueClass: 0),
                AISampleItem(id: "f4", emoji: "🍏", name: LText(zh: "青脆果", en: "Green Apple"), featureX: 0.24, featureY: 0.18, trueClass: 1),
                AISampleItem(id: "f5", emoji: "🥝", name: LText(zh: "硬青果", en: "Hard Green Kiwi"), featureX: 0.18, featureY: 0.28, trueClass: 1),
                AISampleItem(id: "f6", emoji: "🫒", name: LText(zh: "青橄榄", en: "Green Olive"), featureX: 0.15, featureY: 0.16, trueClass: 1)
            ],
            testSet: [
                AISampleItem(id: "ft1", emoji: "🍒", name: LText(zh: "红樱桃", en: "Red Cherry"), featureX: 0.88, featureY: 0.86, trueClass: 0),
                AISampleItem(id: "ft2", emoji: "🍐", name: LText(zh: "生青梨", en: "Unripe Pear"), featureX: 0.22, featureY: 0.24, trueClass: 1),
                AISampleItem(id: "ft3", emoji: "🍊", name: LText(zh: "甜橘子", en: "Sweet Orange"), featureX: 0.80, featureY: 0.78, trueClass: 0),
                AISampleItem(id: "ft4", emoji: "🍋", name: LText(zh: "青酸柠", en: "Sour Lime"), featureX: 0.16, featureY: 0.20, trueClass: 1)
            ]
        )
    ]

    // MARK: - 60-Second CS & AI Concept Sprint Questions

    static let conceptQuestions: [ConceptQuizQuestion] = [
        ConceptQuizQuestion(
            id: "cq1",
            tag: LText(zh: "算法基础", en: "Algorithms"),
            prompt: LText(zh: "如果机器人要向前走 10 步，哪种写法最简洁？", en: "Bit needs to walk 10 steps forward. Which code is cleanest?"),
            options: [
                LText(zh: "重复 10 次 { 前进 }", en: "Repeat 10 { Move Forward }"),
                LText(zh: "写 10 个单独的「前进」", en: "10 separate Move blocks"),
                LText(zh: "左转 10 次", en: "Turn Left 10 times"),
                LText(zh: "什么都不写", en: "Empty program")
            ],
            correctIndex: 0,
            explanation: LText(zh: "循环（Loop）能把重复的动作浓缩成极简代码！", en: "Loops compress repeated steps into clean, short code!")
        ),
        ConceptQuizQuestion(
            id: "cq2",
            tag: LText(zh: "调试 Bug", en: "Debugging"),
            prompt: LText(zh: "编程中我们把程序里的错误称为什么？", en: "What do programmers call a mistake in code?"),
            options: [
                LText(zh: "Bug（小虫子）", en: "A Bug"),
                LText(zh: "Wi-Fi", en: "Wi-Fi"),
                LText(zh: "屏幕亮度", en: "Brightness"),
                LText(zh: "电池", en: "Battery")
            ],
            correctIndex: 0,
            explanation: LText(zh: "1947 年工程师在计算机里真找到过一只飞蛾，从此「捉虫 Debug」成了编程经典词！", en: "In 1947 an engineer actually found a moth inside a computer—giving birth to 'debugging'!")
        ),
        ConceptQuizQuestion(
            id: "cq3",
            tag: LText(zh: "条件判断", en: "Conditionals"),
            prompt: LText(zh: "「如果下雨，就带伞；否则，戴太阳帽」对应哪种编程结构？", en: "'If it rains, take an umbrella; else wear a sun hat' is which concept?"),
            options: [
                LText(zh: "条件分支（If / Else）", en: "If / Else Branching"),
                LText(zh: "无限循环", en: "Infinite Loop"),
                LText(zh: "二进制加法", en: "Binary Addition"),
                LText(zh: "死机", en: "Crash")
            ],
            correctIndex: 0,
            explanation: LText(zh: "If / Else 让程序根据不同情况自动选择对应的行动！", en: "If / Else lets programs pick different actions based on conditions!")
        ),
        ConceptQuizQuestion(
            id: "cq4",
            tag: LText(zh: "计算机底层", en: "Binary"),
            prompt: LText(zh: "计算机内部所有文字、图片和游戏，最终都是用哪两个数字表示的？", en: "Which two digits represent everything inside a computer?"),
            options: [
                LText(zh: "0 和 1（二进制）", en: "0 and 1 (Binary)"),
                LText(zh: "1 和 9", en: "1 and 9"),
                LText(zh: "2 和 5", en: "2 and 5"),
                LText(zh: "8 和 8", en: "8 and 8")
            ],
            correctIndex: 0,
            explanation: LText(zh: "芯片里亿万个小开关只有「关 0」和「开 1」两种状态，这就是二进制！", en: "Billions of tiny switches inside chips are either OFF (0) or ON (1)—that's binary!")
        ),
        ConceptQuizQuestion(
            id: "cq5",
            tag: LText(zh: "Python 语法", en: "Python"),
            prompt: LText(zh: "在 Python 中，`for i in range(4):` 下面的代码会运行几次？", en: "In Python, how many times does `for i in range(4):` run?"),
            options: [
                LText(zh: "4 次", en: "4 times"),
                LText(zh: "3 次", en: "3 times"),
                LText(zh: "5 次", en: "5 times"),
                LText(zh: "1 次", en: "1 time")
            ],
            correctIndex: 0,
            explanation: LText(zh: "`range(4)` 会依次产生 0, 1, 2, 3，一共正好 4 次！", en: "`range(4)` counts 0, 1, 2, 3 — exactly 4 iterations!")
        ),
        ConceptQuizQuestion(
            id: "cq6",
            tag: LText(zh: "函数复用", en: "Functions"),
            prompt: LText(zh: "把一段常用动作打包成函数 `def run_f1():` 最大的好处是什么？", en: "What is the biggest superpower of defining a function `def run_f1():`?"),
            options: [
                LText(zh: "写一次就能重复调用，修改也只需改一处", en: "Write once, reuse everywhere, fix in one place"),
                LText(zh: "让手机变重", en: "Makes the phone heavier"),
                LText(zh: "只能运行一次", en: "Can only run once"),
                LText(zh: "不需要屏幕", en: "Removes the screen")
            ],
            correctIndex: 0,
            explanation: LText(zh: "函数是「抽象与复用」的核心，让大程序清晰好维护！", en: "Functions power abstraction and reuse, keeping big programs clean!")
        ),
        ConceptQuizQuestion(
            id: "cq7",
            tag: LText(zh: "AI 启蒙", en: "AI Literacy"),
            prompt: LText(zh: "如果我们只给 AI 看苹果的图片，却从没给它看过香蕉，测试香蕉时会怎样？", en: "If you only train an AI on apples and never bananas, what happens when it sees a banana?"),
            options: [
                LText(zh: "AI 容易认错，因为缺少香蕉的训练数据", en: "AI will likely misclassify it due to missing data"),
                LText(zh: "AI 会自动长出眼睛", en: "AI grows eyes automatically"),
                LText(zh: "AI 百分百猜对", en: "AI always guesses 100% right"),
                LText(zh: "手机会关机", en: "The phone shuts down")
            ],
            correctIndex: 0,
            explanation: LText(zh: "AI 从数据中学习！训练数据越全面、越均衡，AI 才越聪明。", en: "AI learns from examples! Diverse, balanced training data makes AI smarter.")
        ),
        ConceptQuizQuestion(
            id: "cq8",
            tag: LText(zh: "网络安全", en: "Digital Safety"),
            prompt: LText(zh: "在使用 AI 或编程社区时，下列哪项信息绝对不要随便告诉陌生人或 AI？", en: "Which info should you NEVER share with strangers or public AI bots?"),
            options: [
                LText(zh: "真实家庭住址与账号密码", en: "Home address & passwords"),
                LText(zh: "我最喜欢的编程积木颜色", en: "Favorite block color"),
                LText(zh: "我想做一款太空小游戏", en: "Idea for a space game"),
                LText(zh: "小机器人比特的名字", en: "Bit the robot's name")
            ],
            correctIndex: 0,
            explanation: LText(zh: "保护个人隐私（住址、电话、密码）是数字小公民的第一条准则！", en: "Protecting personal privacy (address, phone, passwords) is Rule #1 online!")
        ),
        ConceptQuizQuestion(
            id: "cq9",
            tag: LText(zh: "变量概念", en: "Variables"),
            prompt: LText(zh: "在游戏里记录「当前得分 = 120」的小盒子，在编程中叫什么？", en: "The labeled box storing `score = 120` in a game is called a..."),
            options: [
                LText(zh: "变量（Variable）", en: "Variable"),
                LText(zh: "像素（Pixel）", en: "Pixel"),
                LText(zh: "蓝牙（Bluetooth）", en: "Bluetooth"),
                LText(zh: "字体（Font）", en: "Font")
            ],
            correctIndex: 0,
            explanation: LText(zh: "变量就像贴了名字标签的收纳盒，里面的数值可以随时更新！", en: "A variable is like a labeled box whose value can update as the game plays!")
        ),
        ConceptQuizQuestion(
            id: "cq10",
            tag: LText(zh: "循环陷阱", en: "Infinite Loop"),
            prompt: LText(zh: "当 `while` 循环的条件永远为真、机器人一直原地打转，这叫什么？", en: "When a `while` loop never ends and Bit spins forever, what is it called?"),
            options: [
                LText(zh: "死循环（无限循环）", en: "Infinite Loop"),
                LText(zh: "函数调用", en: "Function Call"),
                LText(zh: "快捷键", en: "Shortcut"),
                LText(zh: "压缩包", en: "Zip File")
            ],
            correctIndex: 0,
            explanation: LText(zh: "写 `while` 循环时一定要确保条件最终能够结束，避免死循环！", en: "Always ensure a `while` loop can eventually reach its stop condition!")
        ),
        ConceptQuizQuestion(
            id: "cq11",
            tag: LText(zh: "AI 提示词", en: "AI Prompting"),
            prompt: LText(zh: "想让 AI 帮你设计一个小学科学实验，怎样提问（Prompt）效果最好？", en: "What is the best way to prompt an AI to help design a science experiment?"),
            options: [
                LText(zh: "写清楚年级、材料限制和想要的步骤格式", en: "Specify grade level, materials, and step format"),
                LText(zh: "只发两个字「实验」", en: "Just type one word: 'experiment'"),
                LText(zh: "发一串乱码", en: "Send random letters"),
                LText(zh: "不告诉它主题", en: "Leave out the topic")
            ],
            correctIndex: 0,
            explanation: LText(zh: "清晰的「角色 + 目标 + 限制条件」能让 AI 给出精准又安全的回答！", en: "Clear context, goal, and constraints produce much better AI answers!")
        ),
        ConceptQuizQuestion(
            id: "cq12",
            tag: LText(zh: "二进制进阶", en: "Binary Fun"),
            prompt: LText(zh: "二进制数 `101` 换算成我们平时用的十进制是多少？（4 + 0 + 1）", en: "What is binary `101` in regular decimal? (4 + 0 + 1)"),
            options: [
                LText(zh: "5", en: "5"),
                LText(zh: "3", en: "3"),
                LText(zh: "7", en: "7"),
                LText(zh: "10", en: "10")
            ],
            correctIndex: 0,
            explanation: LText(zh: "二进制从右往左各位代表 1、2、4：`1×4 + 0×2 + 1×1 = 5`！", en: "Binary places from right to left are 1, 2, 4: `1×4 + 0×2 + 1×1 = 5`!")
        )
    ]

    // MARK: - Creative Sandbox Starter Templates

    static func sandboxTemplates(_ lang: AppLanguage) -> [SandboxProject] {
        [
            SandboxProject(
                name: lang == .zhHans ? "空白星原" : "Blank Canvas",
                rows: 6, cols: 6,
                grid: parseGrid([
                    "......",
                    "......",
                    "..*...",
                    "......",
                    ".....G",
                    "......"
                ]),
                startPos: GridPos(row: 5, col: 0),
                startDir: .right,
                mainBlocks: []
            ),
            SandboxProject(
                name: lang == .zhHans ? "跳河赛道" : "River Dash",
                rows: 6, cols: 6,
                grid: parseGrid([
                    "######",
                    "#.~*.#",
                    "####.#",
                    "#G*..#",
                    "######",
                    "######"
                ]),
                startPos: GridPos(row: 1, col: 1),
                startDir: .right,
                mainBlocks: [
                    CodeBlock(kind: .whileNotGoal, children: [
                        CodeBlock(kind: .ifElseCondition, condition: .waterAhead,
                                  children: [CodeBlock(kind: .jump)],
                                  elseChildren: [
                                      CodeBlock(kind: .ifElseCondition, condition: .wallAhead,
                                                children: [CodeBlock(kind: .turnRight)],
                                                elseChildren: [CodeBlock(kind: .moveForward)])
                                  ])
                    ])
                ]
            ),
            SandboxProject(
                name: lang == .zhHans ? "传送派对" : "Portal Party",
                rows: 6, cols: 6,
                grid: parseGrid([
                    "######",
                    "#.*P##",
                    "######",
                    "#P.S##",
                    "###DG#",
                    "######"
                ]),
                startPos: GridPos(row: 1, col: 1),
                startDir: .right,
                mainBlocks: []
            ),
            SandboxProject(
                name: lang == .zhHans ? "迷宫画布" : "Maze Starter",
                rows: 6, cols: 6,
                grid: parseGrid([
                    "######",
                    "#..*.#",
                    "##G#.#",
                    "##*#.#",
                    "##*.*#",
                    "######"
                ]),
                startPos: GridPos(row: 1, col: 1),
                startDir: .right,
                mainBlocks: []
            )
        ]
    }
}
