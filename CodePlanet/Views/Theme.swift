import SwiftUI

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

enum AppTheme {
    static let canvas = Color(hex: 0xF4F7FC)
    static let card = Color.white
    static let border = Color(hex: 0xE2EAF2)
    static let textPrimary = Color(hex: 0x1E293B)
    static let textSecondary = Color(hex: 0x64748B)

    static let blue = Color(hex: 0x2589FF)
    static let blueDeep = Color(hex: 0x1562C2)
    static let green = Color(hex: 0x22C55E)
    static let greenDeep = Color(hex: 0x159A45)
    static let orange = Color(hex: 0xFF8A2B)
    static let orangeDeep = Color(hex: 0xD6640E)
    static let gold = Color(hex: 0xFFC800)
    static let goldDeep = Color(hex: 0xD99E00)
    static let coral = Color(hex: 0xEF4444)
    static let coralDeep = Color(hex: 0xC82828)
    static let violet = Color(hex: 0x8B5CF6)
    static let violetDeep = Color(hex: 0x6736C9)
    static let cyan = Color(hex: 0x0EA5E9)
    static let cyanDeep = Color(hex: 0x0379B0)
    static let pink = Color(hex: 0xEC4899)
    static let pinkDeep = Color(hex: 0xBE185D)
    static let teal = Color(hex: 0x14B8A6)
    static let tealDeep = Color(hex: 0x0D8A7B)

    static let codeBg = Color(hex: 0x0F172A)
    static let codeLineHighlight = Color(hex: 0xFACC15).opacity(0.24)
}

/// Tactile 3D extruded button style matching playful kids learning apps.
struct ChunkyButtonStyle: ButtonStyle {
    let fill: Color
    let shadow: Color
    var foreground: Color = .white
    var cornerRadius: CGFloat = 16
    var depth: CGFloat = 4
    var verticalPadding: CGFloat = 13
    var horizontalPadding: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundColor(foreground)
            .padding(.vertical, verticalPadding)
            .padding(.horizontal, horizontalPadding)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(shadow)
                        .offset(y: configuration.isPressed ? 1 : depth)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(fill)
                        .offset(y: configuration.isPressed ? depth - 1 : 0)
                }
            )
            .padding(.bottom, depth)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct PlanetCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppTheme.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(AppTheme.border, lineWidth: 1.5)
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
            )
    }
}

extension View {
    func planetCard(cornerRadius: CGFloat = 20, padding: CGFloat = 16) -> some View {
        modifier(PlanetCardModifier(cornerRadius: cornerRadius, padding: padding))
    }
}
