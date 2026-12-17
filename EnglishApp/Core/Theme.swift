import SwiftUI

extension Font {
    /// System font that grows with the text size chosen in iPhone Settings (Dynamic Type), like
    /// `.system(size:weight:)` at the standard size. The app caps the growth with `.dynamicTypeSize`.
    static func app(_ size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        Font.custom(".AppleSystemUIFont", size: size, relativeTo: textStyle(for: size)).weight(weight)
    }

    /// The text style whose scaling curve suits a font of this size.
    private static func textStyle(for size: CGFloat) -> Font.TextStyle {
        switch size {
        case 30...: return .largeTitle
        case 24..<30: return .title
        case 20..<24: return .title3
        case 17..<20: return .body
        case 15..<17: return .subheadline
        case 13..<15: return .footnote
        default: return .caption
        }
    }
}

extension Color {
    /// Creates a colour from a hex string such as "2F80ED" or "#2F80ED".
    init(hex: String) {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        let value = UInt64(clean, radix: 16) ?? 0
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
}

/// Colours used across MeoLingo (white + ocean blue theme).
enum Theme {
    static let blue900 = Color(hex: "0B3D91")
    static let blue700 = Color(hex: "1259C3")
    static let blue500 = Color(hex: "2F80ED")
    static let blueLight = Color(hex: "3D8EF5")
    static let blue50 = Color(hex: "EEF5FF")
    static let green700 = Color(hex: "15964C")
    static let green500 = Color(hex: "22B35E")
    static let green50 = Color(hex: "E9F8EF")
    static let orange700 = Color(hex: "D96A00")
    static let orange500 = Color(hex: "F08A0C")
    static let orange50 = Color(hex: "FFF4E5")
    static let purple700 = Color(hex: "5A2FC4")
    static let purple500 = Color(hex: "6D3FE0")
    static let purple50 = Color(hex: "F2EDFF")
    static let red500 = Color(hex: "E5484D")
    static let red50 = Color(hex: "FDECEC")
    static let gold = Color(hex: "FFC83D")
    static let flame = Color(hex: "E8730C")
    static let ink = Color(hex: "0F1B2D")
    static let muted = Color(hex: "6B7A90")
    static let faint = Color(hex: "98A5B8")
    static let line = Color(hex: "E6EDF7")
    static let bg = Color(hex: "F7FAFE")
}

/// The chunky, "pressable" button used for main actions.
struct ChunkyButtonStyle: ButtonStyle {
    var top: Color = Theme.blue700
    var bottom: Color = Theme.blueLight
    var edge: Color = Theme.blue900
    var height: CGFloat = 54
    var isOn = true

    static let blue = ChunkyButtonStyle()
    static let orange = ChunkyButtonStyle(top: Color(hex: "FFA329"), bottom: Color(hex: "EE7A0A"), edge: Color(hex: "B85A00"))
    static let green = ChunkyButtonStyle(top: Color(hex: "2CC56F"), bottom: Theme.green700, edge: Color(hex: "0E6E37"))
    static let red = ChunkyButtonStyle(top: Color(hex: "F2676B"), bottom: Theme.red500, edge: Color(hex: "B3292E"))
    static let purple = ChunkyButtonStyle(top: Color(hex: "8A63F0"), bottom: Theme.purple500, edge: Theme.purple700)

    func enabled(_ on: Bool) -> ChunkyButtonStyle {
        var copy = self
        copy.isOn = on
        return copy
    }

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed && isOn
        let grey = Color(hex: "C5CFDC")
        return configuration.label
            .font(.app(17, weight: .heavy))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(LinearGradient(colors: isOn ? [top, bottom] : [grey, grey], startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isOn ? edge : Color(hex: "A9B5C5"))
                    .offset(y: pressed ? 1 : 5)
            )
            .offset(y: pressed ? 4 : 0)
            .animation(.easeOut(duration: 0.08), value: pressed)
    }
}

/// A flat rounded button (white on colour, or tinted).
struct SoftButtonStyle: ButtonStyle {
    var background: Color = .white
    var foreground: Color = Theme.blue700
    var height: CGFloat = 48

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app(16, weight: .heavy))
            .foregroundColor(foreground)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(background))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

extension View {
    /// White rounded card with a hairline border.
    func cardStyle(_ fill: Color = .white, radius: CGFloat = 22, border: Color = Theme.line) -> some View {
        self
            .background(RoundedRectangle(cornerRadius: radius, style: .continuous).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(border, lineWidth: 1))
    }
}
