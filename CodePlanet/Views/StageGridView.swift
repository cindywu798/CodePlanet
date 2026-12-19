import SwiftUI

/// Interactive animated 2D planet grid renderer showing tiles, trails, crystals, gates, portals, and Bit!
struct StageGridView: View {
    let rows: Int
    let cols: Int
    let grid: [[TileType]]
    let step: ExecutionStep
    let robotStage: RobotStage
    let headAccessory: RobotAccessory
    let neckAccessory: RobotAccessory
    let mood: RobotMood
    var onTapTile: ((GridPos) -> Void)? = nil

    var body: some View {
        GeometryReader { geo in
            let maxW = max(120, geo.size.width - 12)
            let maxH = max(120, geo.size.height - 12)
            let tileSize = min(maxW / CGFloat(max(cols, 1)), maxH / CGFloat(max(rows, 1)), 54)
            let boardW = tileSize * CGFloat(cols)
            let boardH = tileSize * CGFloat(rows)

            ZStack(alignment: .topLeading) {
                // Grid cells
                VStack(spacing: 0) {
                    ForEach(0..<rows, id: \.self) { r in
                        HStack(spacing: 0) {
                            ForEach(0..<cols, id: \.self) { c in
                                let pos = GridPos(row: r, col: c)
                                let tile = (r < grid.count && c < grid[r].count) ? grid[r][c] : .empty
                                tileView(tile: tile, pos: pos, size: tileSize)
                                    .onTapGesture {
                                        onTapTile?(pos)
                                    }
                            }
                        }
                    }
                }

                // Animated Bit robot token on top of grid
                robotToken(size: tileSize)
                    .position(
                        x: (CGFloat(step.pos.col) + 0.5) * tileSize,
                        y: (CGFloat(step.pos.row) + 0.5) * tileSize
                    )
                    .animation(.spring(response: 0.28, dampingFraction: 0.74), value: step.pos)
                    .animation(.easeInOut(duration: 0.2), value: step.dir)
            }
            .frame(width: boardW, height: boardH)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color(hex: 0xCBD5E1), lineWidth: 2)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @ViewBuilder
    private func tileView(tile: TileType, pos: GridPos, size: CGFloat) -> some View {
        let isChecker = (pos.row + pos.col) % 2 == 0
        let inTrail = step.trail.contains(pos)
        let collected = step.collectedGems.contains(pos)
        let switchOn = step.toggledSwitches.contains(pos)

        ZStack {
            // Base floor
            Rectangle()
                .fill(baseColor(tile: tile, isChecker: isChecker))

            // Footstep trail dot
            if inTrail && tile != .wall && tile != .water {
                Circle()
                    .fill(Color(hex: 0x38BDF8).opacity(0.32))
                    .frame(width: size * 0.28, height: size * 0.28)
            }

            // Tile decoration
            switch tile {
            case .empty:
                EmptyView()
            case .wall:
                RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x475569), Color(hex: 0x1E293B)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .padding(size * 0.08)
                    .overlay(
                        Image(systemName: "mountain.2.fill")
                            .font(.system(size: size * 0.34, weight: .bold))
                            .foregroundColor(Color(hex: 0x94A3B8).opacity(0.75))
                    )
            case .water:
                ZStack {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: 0x38BDF8), Color(hex: 0x0284C7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    Image(systemName: "water.waves")
                        .font(.system(size: size * 0.42, weight: .bold))
                        .foregroundColor(.white.opacity(0.85))
                }
            case .gem:
                if !collected {
                    ZStack {
                        Circle()
                            .fill(Color(hex: 0xFEF08A).opacity(0.55))
                            .frame(width: size * 0.64, height: size * 0.64)
                        Image(systemName: "diamond.fill")
                            .font(.system(size: size * 0.44, weight: .bold))
                            .foregroundColor(Color(hex: 0xF59E0B))
                            .shadow(color: Color.yellow.opacity(0.6), radius: 3)
                    }
                }
            case .switchTile:
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                        .fill(switchOn ? Color(hex: 0x22C55E) : Color(hex: 0xF97316))
                        .frame(width: size * 0.68, height: size * 0.68)
                    Image(systemName: switchOn ? "checkmark.circle.fill" : "power")
                        .font(.system(size: size * 0.36, weight: .black))
                        .foregroundColor(.white)
                }
            case .gate:
                if step.gatesOpen {
                    RoundedRectangle(cornerRadius: size * 0.16, style: .continuous)
                        .stroke(Color(hex: 0x22C55E).opacity(0.65), style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                        .padding(size * 0.12)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: size * 0.18, style: .continuous)
                            .fill(Color(hex: 0xEF4444).opacity(0.88))
                            .padding(size * 0.08)
                        Image(systemName: "lock.fill")
                            .font(.system(size: size * 0.36, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            case .portal:
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: 0x67E8F9), Color(hex: 0x6366F1)],
                                center: .center,
                                startRadius: 2,
                                endRadius: size * 0.42
                            )
                        )
                        .frame(width: size * 0.74, height: size * 0.74)
                    Image(systemName: "hurricane")
                        .font(.system(size: size * 0.38, weight: .bold))
                        .foregroundColor(.white)
                }
            case .goal:
                ZStack {
                    Circle()
                        .fill(Color(hex: 0x22C55E).opacity(0.24))
                        .frame(width: size * 0.80, height: size * 0.80)
                    Image(systemName: "flag.checkered.circle.fill")
                        .font(.system(size: size * 0.56, weight: .bold))
                        .foregroundColor(Color(hex: 0x16A34A))
                }
            }
        }
        .frame(width: size, height: size)
        .overlay(
            Rectangle()
                .stroke(Color(hex: 0xCBD5E1).opacity(0.45), lineWidth: 0.6)
        )
    }

    private func baseColor(tile: TileType, isChecker: Bool) -> Color {
        switch tile {
        case .wall:
            return Color(hex: 0x334155)
        case .water:
            return Color(hex: 0x0EA5E9)
        default:
            return isChecker ? Color(hex: 0xF8FAFC) : Color(hex: 0xEEF4FB)
        }
    }

    private func robotToken(size: CGFloat) -> some View {
        ZStack {
            // Directional pointer ring
            Circle()
                .fill(Color.white.opacity(0.92))
                .frame(width: size * 0.84, height: size * 0.84)
                .shadow(color: AppTheme.blue.opacity(0.32), radius: 4, y: 2)

            // Facing direction triangle badge
            Image(systemName: "arrowtriangle.right.fill")
                .font(.system(size: size * 0.24, weight: .black))
                .foregroundColor(AppTheme.orange)
                .offset(x: size * 0.39)
                .rotationEffect(.degrees(step.dir.angleDegrees))

            RobotMascotView(
                stage: robotStage,
                headAccessory: headAccessory,
                neckAccessory: neckAccessory,
                mood: mood,
                size: size * 0.74
            )
        }
    }
}
