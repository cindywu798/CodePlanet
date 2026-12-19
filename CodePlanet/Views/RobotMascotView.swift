import SwiftUI

enum RobotMood {
    case happy
    case thinking
    case cheering
    case coding
    case shocked
}

/// Hand-crafted pure SwiftUI vector mascot: "比特 (Bit)" with 5 visual stages, expressions, and wearable accessories.
struct RobotMascotView: View {
    let stage: RobotStage
    let headAccessory: RobotAccessory
    let neckAccessory: RobotAccessory
    var mood: RobotMood = .happy
    var size: CGFloat = 120

    @State private var floatUp = false
    @State private var blink = false

    private var bodyColors: (top: Color, bottom: Color, trim: Color) {
        switch stage {
        case .cardboard:
            return (Color(hex: 0x60A5FA), Color(hex: 0x2563EB), Color(hex: 0xBAE6FD))
        case .blockBot:
            return (Color(hex: 0x38BDF8), Color(hex: 0x0284C7), Color(hex: 0xFDE047))
        case .chipPilot:
            return (Color(hex: 0x34D399), Color(hex: 0x059669), Color(hex: 0xA7F3D0))
        case .quantumArchitect:
            return (Color(hex: 0xA78BFA), Color(hex: 0x6D28D9), Color(hex: 0xF9A8D4))
        case .galaxyKing:
            return (Color(hex: 0xFBBF24), Color(hex: 0xEA580C), Color(hex: 0xFEF08A))
        }
    }

    var body: some View {
        let s = size / 120.0
        ZStack {
            // Soft ambient halo
            Circle()
                .fill(bodyColors.top.opacity(0.16))
                .frame(width: 108 * s, height: 108 * s)
                .offset(y: 6 * s)

            // Back cape (if equipped)
            if neckAccessory == .laserCape {
                RoundedRectangle(cornerRadius: 18 * s, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x8B5CF6), Color(hex: 0xEC4899)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 82 * s, height: 52 * s)
                    .offset(y: 34 * s)
            }

            // AI Halo (behind head)
            if headAccessory == .aiHalo {
                Ellipse()
                    .stroke(
                        LinearGradient(colors: [Color(hex: 0x38BDF8), Color(hex: 0xFACC15)], startPoint: .leading, endPoint: .trailing),
                        lineWidth: 4.5 * s
                    )
                    .frame(width: 64 * s, height: 18 * s)
                    .offset(y: -48 * s)
            }

            // Body torso
            ZStack {
                RoundedRectangle(cornerRadius: 16 * s, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [bodyColors.top, bodyColors.bottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 52 * s, height: 34 * s)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16 * s, style: .continuous)
                            .stroke(Color.white.opacity(0.45), lineWidth: 2 * s)
                    )

                // Chest energy core
                HStack(spacing: 5 * s) {
                    Circle().fill(bodyColors.trim).frame(width: 7 * s, height: 7 * s)
                    RoundedRectangle(cornerRadius: 3 * s)
                        .fill(Color.white.opacity(0.85))
                        .frame(width: 16 * s, height: 6 * s)
                    Circle().fill(Color(hex: 0x4ADE80)).frame(width: 7 * s, height: 7 * s)
                }
            }
            .offset(y: 34 * s)

            // Cute side arms
            HStack(spacing: 58 * s) {
                Capsule()
                    .fill(bodyColors.bottom)
                    .frame(width: 12 * s, height: 22 * s)
                    .rotationEffect(.degrees(mood == .cheering ? 38 : 16))
                Capsule()
                    .fill(bodyColors.bottom)
                    .frame(width: 12 * s, height: 22 * s)
                    .rotationEffect(.degrees(mood == .cheering ? -38 : -16))
            }
            .offset(y: mood == .cheering ? 24 * s : 32 * s)

            // Pixel scarf (neck)
            if neckAccessory == .pixelScarf {
                ZStack {
                    Capsule()
                        .fill(Color(hex: 0xFF5A5F))
                        .frame(width: 56 * s, height: 12 * s)
                    RoundedRectangle(cornerRadius: 4 * s)
                        .fill(Color(hex: 0xFF8A2B))
                        .frame(width: 12 * s, height: 22 * s)
                        .offset(x: 16 * s, y: 10 * s)
                }
                .offset(y: 19 * s)
            }

            // Antenna
            VStack(spacing: 0) {
                Circle()
                    .fill(mood == .shocked ? Color(hex: 0xEF4444) : Color(hex: 0xFACC15))
                    .frame(width: 13 * s, height: 13 * s)
                    .shadow(color: Color(hex: 0xFACC15).opacity(0.75), radius: 5 * s)
                Rectangle()
                    .fill(Color(hex: 0x94A3B8))
                    .frame(width: 4 * s, height: 13 * s)
            }
            .offset(y: -43 * s)

            // Head shell
            ZStack {
                // Ear pods
                HStack(spacing: 68 * s) {
                    RoundedRectangle(cornerRadius: 6 * s)
                        .fill(bodyColors.bottom)
                        .frame(width: 10 * s, height: 22 * s)
                    RoundedRectangle(cornerRadius: 6 * s)
                        .fill(bodyColors.bottom)
                        .frame(width: 10 * s, height: 22 * s)
                }

                RoundedRectangle(cornerRadius: 24 * s, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [bodyColors.top, bodyColors.bottom],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 72 * s, height: 56 * s)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24 * s, style: .continuous)
                            .stroke(Color.white.opacity(0.65), lineWidth: 2.5 * s)
                    )

                // Dark glossy LED visor
                RoundedRectangle(cornerRadius: 16 * s, style: .continuous)
                    .fill(Color(hex: 0x0F172A))
                    .frame(width: 56 * s, height: 36 * s)

                // Face expressions inside LED visor
                faceView(s: s)

                // Head accessories
                if headAccessory == .geekGlasses {
                    HStack(spacing: 6 * s) {
                        RoundedRectangle(cornerRadius: 5 * s)
                            .stroke(Color(hex: 0xFACC15), lineWidth: 2.6 * s)
                            .frame(width: 21 * s, height: 15 * s)
                        RoundedRectangle(cornerRadius: 5 * s)
                            .stroke(Color(hex: 0xFACC15), lineWidth: 2.6 * s)
                            .frame(width: 21 * s, height: 15 * s)
                    }
                    .offset(y: -2 * s)
                }

                if headAccessory == .astroHelmet {
                    RoundedRectangle(cornerRadius: 26 * s, style: .continuous)
                        .stroke(Color(hex: 0x38BDF8).opacity(0.85), lineWidth: 3.5 * s)
                        .background(
                            RoundedRectangle(cornerRadius: 26 * s, style: .continuous)
                                .fill(Color(hex: 0xBAE6FD).opacity(0.18))
                        )
                        .frame(width: 78 * s, height: 62 * s)
                }

                if headAccessory == .antennaCrown {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 20 * s, weight: .bold))
                        .foregroundColor(Color(hex: 0xFACC15))
                        .shadow(color: Color.orange.opacity(0.4), radius: 3 * s, y: 1)
                        .offset(y: -33 * s)
                }
            }
            .offset(y: -6 * s)
        }
        .frame(width: size, height: size)
        .offset(y: floatUp ? -3 * s : 3 * s)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                floatUp = true
            }
        }
    }

    @ViewBuilder
    private func faceView(s: CGFloat) -> some View {
        VStack(spacing: 4 * s) {
            HStack(spacing: 14 * s) {
                switch mood {
                case .happy, .coding:
                    RoundedRectangle(cornerRadius: 4 * s)
                        .fill(Color(hex: 0x38BDF8))
                        .frame(width: 10 * s, height: blink ? 2 * s : 11 * s)
                    RoundedRectangle(cornerRadius: 4 * s)
                        .fill(Color(hex: 0x38BDF8))
                        .frame(width: 10 * s, height: blink ? 2 * s : 11 * s)
                case .cheering:
                    Text("^")
                        .font(.system(size: 16 * s, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: 0x4ADE80))
                    Text("^")
                        .font(.system(size: 16 * s, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: 0x4ADE80))
                case .thinking:
                    Circle().fill(Color(hex: 0xFACC15)).frame(width: 9 * s, height: 9 * s)
                    RoundedRectangle(cornerRadius: 2 * s).fill(Color(hex: 0xFACC15)).frame(width: 10 * s, height: 4 * s)
                case .shocked:
                    Text("×")
                        .font(.system(size: 15 * s, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: 0xFB7185))
                    Text("×")
                        .font(.system(size: 15 * s, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: 0xFB7185))
                }
            }

            // Cute mouth + cheeks
            HStack(spacing: 10 * s) {
                Circle().fill(Color(hex: 0xF472B6).opacity(0.65)).frame(width: 5 * s, height: 5 * s)
                Capsule()
                    .fill(mood == .shocked ? Color(hex: 0xFB7185) : Color(hex: 0x38BDF8))
                    .frame(width: mood == .cheering ? 14 * s : 10 * s, height: mood == .shocked ? 6 * s : 3.5 * s)
                Circle().fill(Color(hex: 0xF472B6).opacity(0.65)).frame(width: 5 * s, height: 5 * s)
            }
        }
    }
}
