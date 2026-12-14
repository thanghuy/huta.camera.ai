// Generates the app icon (1024x1024 PNG, Palette yellow500 on graphite900).
// Usage: swift scripts/make-app-icon.swift CameraAI/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// Camera.AI app icon: yellow viewfinder brackets around a pose-guide figure.
let size = 1024
let S = CGFloat(size)
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                    space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}

// Flip so y goes down (easier to reason about).
ctx.translateBy(x: 0, y: S)
ctx.scaleBy(x: 1, y: -1)

// Background: subtle diagonal dark gradient.
let bg = CGGradient(colorsSpace: cs, colors: [rgb(0x34322D), rgb(0x1C1C1E), rgb(0x121212)] as CFArray,
                    locations: [0, 0.55, 1])!
ctx.drawLinearGradient(bg, start: .zero, end: CGPoint(x: S, y: S), options: [])

// Soft yellow glow behind the figure.
let glow = CGGradient(colorsSpace: cs, colors: [rgb(0xFFC72C, 0.22), rgb(0xFFC72C, 0)] as CFArray,
                      locations: [0, 1])!
ctx.drawRadialGradient(glow, startCenter: CGPoint(x: S / 2, y: S * 0.56), startRadius: 0,
                       endCenter: CGPoint(x: S / 2, y: S * 0.56), endRadius: S * 0.42, options: [])

// Viewfinder corner brackets.
let accent = rgb(0xFFC72C)
let inset: CGFloat = 196
let arm: CGFloat = 150
let r: CGFloat = 64
ctx.setStrokeColor(accent)
ctx.setLineWidth(54)
ctx.setLineCap(.round)
ctx.setLineJoin(.round)
let lo = inset, hi = S - inset
let corners: [(CGPoint, CGFloat, CGFloat)] = [
    (CGPoint(x: lo, y: lo), 1, 1), (CGPoint(x: hi, y: lo), -1, 1),
    (CGPoint(x: lo, y: hi), 1, -1), (CGPoint(x: hi, y: hi), -1, -1),
]
for (c, dx, dy) in corners {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: c.x, y: c.y + dy * arm))
    p.addArc(tangent1End: c, tangent2End: CGPoint(x: c.x + dx * arm, y: c.y), radius: r)
    p.addLine(to: CGPoint(x: c.x + dx * arm, y: c.y))
    ctx.addPath(p)
    ctx.strokePath()
}

// Figure: head + shoulders bust in Palette.mist100, rounded at the bottom.
let figure = rgb(0xF2F2F4)
ctx.setFillColor(figure)
let cx = S / 2
ctx.fillEllipse(in: CGRect(x: cx - 92, y: 330, width: 184, height: 184))
let body = CGMutablePath()
let top: CGFloat = 548, bottom: CGFloat = 742
body.move(to: CGPoint(x: cx - 196, y: top + 110))
body.addCurve(to: CGPoint(x: cx, y: top),
              control1: CGPoint(x: cx - 196, y: top + 30), control2: CGPoint(x: cx - 120, y: top))
body.addCurve(to: CGPoint(x: cx + 196, y: top + 110),
              control1: CGPoint(x: cx + 120, y: top), control2: CGPoint(x: cx + 196, y: top + 30))
body.addLine(to: CGPoint(x: cx + 196, y: bottom - 48))
body.addQuadCurve(to: CGPoint(x: cx + 148, y: bottom), control: CGPoint(x: cx + 196, y: bottom))
body.addLine(to: CGPoint(x: cx - 148, y: bottom))
body.addQuadCurve(to: CGPoint(x: cx - 196, y: bottom - 48), control: CGPoint(x: cx - 196, y: bottom))
body.closeSubpath()
ctx.addPath(body)
ctx.fillPath()

// AI spark (four-point star) top-right inside the frame.
func sparkle(_ c: CGPoint, _ R: CGFloat) {
    let p = CGMutablePath()
    let k = R * 0.22
    p.move(to: CGPoint(x: c.x, y: c.y - R))
    p.addQuadCurve(to: CGPoint(x: c.x + R, y: c.y), control: CGPoint(x: c.x + k, y: c.y - k))
    p.addQuadCurve(to: CGPoint(x: c.x, y: c.y + R), control: CGPoint(x: c.x + k, y: c.y + k))
    p.addQuadCurve(to: CGPoint(x: c.x - R, y: c.y), control: CGPoint(x: c.x - k, y: c.y + k))
    p.addQuadCurve(to: CGPoint(x: c.x, y: c.y - R), control: CGPoint(x: c.x - k, y: c.y - k))
    ctx.addPath(p)
    ctx.setFillColor(accent)
    ctx.fillPath()
}
sparkle(CGPoint(x: 690, y: 352), 62)
sparkle(CGPoint(x: 760, y: 446), 30)

let img = ctx.makeImage()!
let url = URL(fileURLWithPath: CommandLine.arguments[1])
let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, img, nil)
CGImageDestinationFinalize(dest)
print("wrote", url.path)
