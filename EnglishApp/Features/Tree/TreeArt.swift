import SwiftUI

/// Draws a tree of a given species and growth stage (0 = seed … 5 = fruiting) in a 200×200 space.
struct TreeArtView: View {
    let species: TreeSpecies
    let stage: Int
    var wilted = false

    var body: some View {
        Canvas { context, size in
            var ctx = context
            ctx.scaleBy(x: size.width / 200, y: size.height / 200)
            TreePainter.draw(species: species, stage: stage, in: ctx)
        }
        .saturation(wilted ? 0.2 : 1)
        .opacity(wilted ? 0.85 : 1)
        .rotationEffect(.degrees(wilted ? -4 : 0), anchor: .bottom)
    }
}

private struct Palette {
    let dark: Color
    let light: Color
    let highlight: Color
    let trunk: Color
    let fruit: Color?
    let fruitShine: Color
}

enum TreePainter {
    private static func palette(_ species: TreeSpecies) -> Palette {
        switch species {
        case .cam: return Palette(dark: Color(hex: "23914D"), light: Color(hex: "33B25F"), highlight: Color(hex: "7BDC8F"), trunk: Color(hex: "8B5E3C"), fruit: Color(hex: "FF9A1F"), fruitShine: Color(hex: "FFD8A8"))
        case .anhdao: return Palette(dark: Color(hex: "E46A9C"), light: Color(hex: "F59BC1"), highlight: Color(hex: "FFD3E4"), trunk: Color(hex: "6E4A3A"), fruit: nil, fruitShine: .white)
        case .tao: return Palette(dark: Color(hex: "23914D"), light: Color(hex: "33B25F"), highlight: Color(hex: "7BDC8F"), trunk: Color(hex: "8B5E3C"), fruit: Color(hex: "E8343A"), fruitShine: Color(hex: "FFB3B3"))
        case .phong: return Palette(dark: Color(hex: "D9481F"), light: Color(hex: "F27A2E"), highlight: Color(hex: "FFB067"), trunk: Color(hex: "7A4B33"), fruit: nil, fruitShine: .white)
        case .dua: return Palette(dark: Color(hex: "23914D"), light: Color(hex: "3DBE6A"), highlight: Color(hex: "4FD27C"), trunk: Color(hex: "A0774F"), fruit: Color(hex: "7A4E2A"), fruitShine: Color(hex: "A8714B"))
        case .cothu: return Palette(dark: Color(hex: "1E6B3A"), light: Color(hex: "2E8B4A"), highlight: Color(hex: "5CC27A"), trunk: Color(hex: "6B4528"), fruit: nil, fruitShine: .white)
        }
    }

    static func draw(species: TreeSpecies, stage: Int, in ctx: GraphicsContext) {
        soil(ctx)
        switch stage {
        case ...0:
            ellipse(ctx, 100, 176, 9, 6, 0, Color(hex: "6B4528"))
            ellipse(ctx, 97, 174, 3, 2, 0, Color(hex: "A8714B"))
        case 1:
            sprout(ctx, tall: false)
        case 2:
            sprout(ctx, tall: true)
        default:
            if species == .dua {
                var c = ctx
                let scale: CGFloat = stage == 3 ? 0.68 : 1
                c.translateBy(x: 100, y: 184)
                c.scaleBy(x: scale, y: scale)
                c.translateBy(x: -100, y: -184)
                palm(c, coconuts: stage >= 5)
            } else if species == .cothu {
                ancient(ctx, small: stage == 3)
            } else {
                broadleaf(ctx, species: species, big: stage >= 4, fruiting: stage >= 5)
            }
        }
    }

    // MARK: Parts

    private static func circle(_ ctx: GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: Color) {
        ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(color))
    }

    private static func ellipse(_ ctx: GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ degrees: Double, _ color: Color) {
        var c = ctx
        c.translateBy(x: x, y: y)
        c.rotate(by: .degrees(degrees))
        c.fill(Path(ellipseIn: CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2)), with: .color(color))
    }

    private static func soil(_ ctx: GraphicsContext) {
        ellipse(ctx, 100, 186, 46, 10, 0, Color(hex: "8A5A3B"))
        ellipse(ctx, 100, 183, 40, 7, 0, Color(hex: "A8714B"))
    }

    private static func trunk(_ ctx: GraphicsContext, top: CGFloat, width w: CGFloat, color: Color) {
        var p = Path()
        p.move(to: CGPoint(x: 100 - w, y: 184))
        p.addCurve(to: CGPoint(x: 100, y: top), control1: CGPoint(x: 100 - w * 0.6, y: 150), control2: CGPoint(x: 100 - w * 0.4, y: top + 30))
        p.addCurve(to: CGPoint(x: 100 + w, y: 184), control1: CGPoint(x: 100 + w * 0.4, y: top + 30), control2: CGPoint(x: 100 + w * 0.6, y: 150))
        p.closeSubpath()
        ctx.fill(p, with: .color(color))
    }

    private static func canopy(_ ctx: GraphicsContext, cy: CGFloat, r: CGFloat, _ pal: Palette) {
        circle(ctx, 100 - r * 0.62, cy + r * 0.18, r * 0.62, pal.dark)
        circle(ctx, 100 + r * 0.62, cy + r * 0.18, r * 0.62, pal.dark)
        circle(ctx, 100, cy - r * 0.2, r * 0.78, pal.light)
        circle(ctx, 100 - r * 0.3, cy - r * 0.35, r * 0.3, pal.highlight.opacity(0.7))
    }

    private static func sprout(_ ctx: GraphicsContext, tall: Bool) {
        var stem = Path()
        stem.move(to: CGPoint(x: 100, y: 182))
        if tall {
            stem.addCurve(to: CGPoint(x: 101, y: 96), control1: CGPoint(x: 99, y: 150), control2: CGPoint(x: 97, y: 128))
        } else {
            stem.addLine(to: CGPoint(x: 100, y: 160))
        }
        ctx.stroke(stem, with: .color(Color(hex: "3E9B4F")), style: StrokeStyle(lineWidth: tall ? 6 : 5, lineCap: .round))
        if tall {
            ellipse(ctx, 80, 150, 20, 9, -28, Color(hex: "2FA55A"))
            ellipse(ctx, 121, 136, 21, 9, 26, Color(hex: "3DBE6A"))
            ellipse(ctx, 83, 116, 18, 8, -32, Color(hex: "3DBE6A"))
            ellipse(ctx, 117, 104, 17, 8, 30, Color(hex: "2FA55A"))
            ellipse(ctx, 101, 88, 10, 15, 0, Color(hex: "4FD27C"))
        } else {
            ellipse(ctx, 88, 156, 13, 7, -25, Color(hex: "3DBE6A"))
            ellipse(ctx, 112, 156, 13, 7, 25, Color(hex: "2FA55A"))
        }
    }

    private static let fruitSpots: [CGPoint] = [
        CGPoint(x: 62, y: 78), CGPoint(x: 96, y: 52), CGPoint(x: 134, y: 70),
        CGPoint(x: 118, y: 104), CGPoint(x: 78, y: 110), CGPoint(x: 146, y: 96),
    ]

    private static func broadleaf(_ ctx: GraphicsContext, species: TreeSpecies, big: Bool, fruiting: Bool) {
        let pal = palette(species)
        if big {
            trunk(ctx, top: 100, width: 14, color: pal.trunk)
            canopy(ctx, cy: 78, r: 66, pal)
        } else {
            trunk(ctx, top: 110, width: 9, color: pal.trunk)
            canopy(ctx, cy: 92, r: 44, pal)
        }
        guard big && fruiting else { return }
        if let fruit = pal.fruit {
            for p in fruitSpots {
                circle(ctx, p.x, p.y, 8, fruit)
                circle(ctx, p.x - 2.5, p.y - 2.5, 2.4, pal.fruitShine)
                var stalk = Path()
                stalk.move(to: CGPoint(x: p.x, y: p.y - 8))
                stalk.addLine(to: CGPoint(x: p.x + 2, y: p.y - 12))
                ctx.stroke(stalk, with: .color(Color(hex: "2E7D32")), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
        } else if species == .anhdao {
            let spots = fruitSpots + [CGPoint(x: 100, y: 86), CGPoint(x: 70, y: 96), CGPoint(x: 128, y: 88), CGPoint(x: 88, y: 66)]
            for p in spots {
                circle(ctx, p.x, p.y, 5, Color(hex: "FFF0F6"))
                circle(ctx, p.x, p.y, 1.8, Color(hex: "E2487D"))
            }
        } else if species == .phong {
            ellipse(ctx, 40, 170, 6, 3, 30, pal.light)
            ellipse(ctx, 160, 176, 6, 3, -20, pal.dark)
            ellipse(ctx, 150, 158, 5, 2.5, 40, pal.light)
        }
    }

    private static func palm(_ ctx: GraphicsContext, coconuts: Bool) {
        let pal = palette(.dua)
        var stem = Path()
        stem.move(to: CGPoint(x: 98, y: 184))
        stem.addCurve(to: CGPoint(x: 110, y: 72), control1: CGPoint(x: 104, y: 150), control2: CGPoint(x: 116, y: 110))
        ctx.stroke(stem, with: .color(pal.trunk), style: StrokeStyle(lineWidth: 13, lineCap: .round))
        for y in stride(from: CGFloat(170), through: 98, by: -18) {
            var ring = Path()
            let x = 97 + (184 - y) * 0.09
            ring.move(to: CGPoint(x: x, y: y))
            ring.addLine(to: CGPoint(x: x + 13, y: y))
            ctx.stroke(ring, with: .color(Color(hex: "7E5A37")), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        let fronds: [(Double, Color)] = [(-165, pal.dark), (-125, pal.light), (-55, pal.light), (-15, pal.dark), (25, Color(hex: "23914D")), (155, Color(hex: "23914D")), (-90, pal.highlight)]
        for (angle, color) in fronds {
            let r = angle * .pi / 180
            let droop: CGFloat = (abs(angle) > 90 || angle > 0) ? 8 : 0
            ellipse(ctx, 110 + CGFloat(cos(r)) * 32, 70 + CGFloat(sin(r)) * 22 + droop, 36, 8, angle, color)
        }
        if coconuts {
            circle(ctx, 104, 80, 7, Color(hex: "7A4E2A"))
            circle(ctx, 116, 82, 7, Color(hex: "6A4222"))
            circle(ctx, 110, 88, 7, Color(hex: "7A4E2A"))
        }
    }

    private static func ancient(_ ctx: GraphicsContext, small: Bool) {
        let pal = palette(.cothu)
        var c = ctx
        if small {
            c.translateBy(x: 100, y: 184)
            c.scaleBy(x: 0.7, y: 0.7)
            c.translateBy(x: -100, y: -184)
        }
        trunk(c, top: 96, width: 24, color: pal.trunk)
        circle(c, 52, 96, 44, pal.dark)
        circle(c, 148, 96, 44, pal.dark)
        circle(c, 100, 64, 56, pal.light)
        circle(c, 76, 54, 18, pal.highlight.opacity(0.6))
    }
}
