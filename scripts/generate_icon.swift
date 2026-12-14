import Foundation
import AppKit

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: swift generate_icon.swift <output_icns_path>\n", stderr)
    exit(1)
}

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: outputURL.deletingLastPathComponent(), withIntermediateDirectories: true)

func renderIconPNG(pixelSize: Int) -> Data? {
    let size = CGFloat(pixelSize)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .calibratedRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { return nil }

    NSGraphicsContext.saveGraphicsState()
    guard let context = NSGraphicsContext(bitmapImageRep: rep) else { return nil }
    NSGraphicsContext.current = context
    let cg = context.cgContext
    cg.setAllowsAntialiasing(true)
    cg.setShouldAntialias(true)

    let inset = size * 0.08
    let rect = CGRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
    let cornerRadius = rect.width * 0.225
    let path = CGPath(roundedRect: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

    // Deep petrol teal gradient (#1b7278 -> #0f4549)
    cg.saveGState()
    cg.addPath(path)
    cg.clip()
    let colors = [
        NSColor(calibratedRed: 0.11, green: 0.47, blue: 0.49, alpha: 1.0).cgColor,
        NSColor(calibratedRed: 0.06, green: 0.27, blue: 0.29, alpha: 1.0).cgColor
    ] as CFArray
    if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0]) {
        cg.drawLinearGradient(
            gradient,
            start: CGPoint(x: rect.midX, y: rect.maxY),
            end: CGPoint(x: rect.midX, y: rect.minY),
            options: []
        )
    }
    cg.restoreGState()

    // Subtle inner highlight border
    cg.addPath(path)
    cg.setStrokeColor(NSColor(calibratedWhite: 1.0, alpha: 0.18).cgColor)
    cg.setLineWidth(max(1.0, size * 0.014))
    cg.strokePath()

    // Crisp viewfinder brackets + center lens dot in warm off-white (#fbfbf9)
    let strokeColor = NSColor(calibratedRed: 0.984, green: 0.984, blue: 0.976, alpha: 1.0).cgColor
    cg.setStrokeColor(strokeColor)
    cg.setLineWidth(max(1.5, size * 0.052))
    cg.setLineCap(.round)
    cg.setLineJoin(.round)

    let vfMargin = size * 0.27
    let vfMin = vfMargin
    let vfMax = size - vfMargin
    let arm = size * 0.13

    // Top-left
    cg.move(to: CGPoint(x: vfMin, y: vfMax - arm))
    cg.addLine(to: CGPoint(x: vfMin, y: vfMax))
    cg.addLine(to: CGPoint(x: vfMin + arm, y: vfMax))
    // Top-right
    cg.move(to: CGPoint(x: vfMax - arm, y: vfMax))
    cg.addLine(to: CGPoint(x: vfMax, y: vfMax))
    cg.addLine(to: CGPoint(x: vfMax, y: vfMax - arm))
    // Bottom-left
    cg.move(to: CGPoint(x: vfMin, y: vfMin + arm))
    cg.addLine(to: CGPoint(x: vfMin, y: vfMin))
    cg.addLine(to: CGPoint(x: vfMin + arm, y: vfMin))
    // Bottom-right
    cg.move(to: CGPoint(x: vfMax - arm, y: vfMin))
    cg.addLine(to: CGPoint(x: vfMax, y: vfMin))
    cg.addLine(to: CGPoint(x: vfMax, y: vfMin + arm))
    cg.strokePath()

    let ringRadius = size * 0.115
    let ringRect = CGRect(
        x: size * 0.5 - ringRadius,
        y: size * 0.5 - ringRadius,
        width: ringRadius * 2,
        height: ringRadius * 2
    )
    cg.setFillColor(strokeColor)
    cg.fillEllipse(in: ringRect)

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

func appendUInt32BE(_ data: inout Data, _ value: UInt32) {
    var be = value.bigEndian
    withUnsafeBytes(of: &be) { data.append(contentsOf: $0) }
}

// Standard PNG-backed Apple ICNS types
let chunks: [(String, Int)] = [
    ("icp4", 16),
    ("icp5", 32),
    ("icp6", 64),
    ("ic07", 128),
    ("ic08", 256),
    ("ic09", 512),
    ("ic10", 1024),
    ("ic11", 32),
    ("ic12", 64),
    ("ic13", 256),
    ("ic14", 512)
]

var body = Data()
for (code, pixels) in chunks {
    guard let png = renderIconPNG(pixelSize: pixels) else { continue }
    body.append(contentsOf: code.utf8)
    appendUInt32BE(&body, UInt32(8 + png.count))
    body.append(png)
}

var icns = Data()
icns.append(contentsOf: "icns".utf8)
appendUInt32BE(&icns, UInt32(8 + body.count))
icns.append(body)

try icns.write(to: outputURL)
