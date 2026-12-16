// ストアの写真（6.9インチ 1320x2868）に見出しの帯を付ける（12/16・競合との違いを見せる）
// 使い方: swift tools/store_shot.swift <入力.png> <出力.png> "<見出し1行目>" "<見出し2行目>"
import AppKit

let a = CommandLine.arguments
guard a.count >= 5, let src = NSImage(contentsOfFile: a[1]) else { print("usage"); exit(1) }
let W: CGFloat = 1320, H: CGFloat = 2868, band: CGFloat = 560
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8,
                           samplesPerPixel: 3, hasAlpha: false, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
// 背景：寄席の朱と墨
NSColor(red: 0.56, green: 0.11, blue: 0.09, alpha: 1).setFill(); NSRect(x: 0, y: 0, width: W, height: H).fill()
NSColor(red: 0.76, green: 0.65, blue: 0.31, alpha: 1).setFill(); NSRect(x: 0, y: H - band - 10, width: W, height: 10).fill()
// 画面（縦横比を保って帯の下に収める・角を丸める）
let availH = H - band - 70, sz = src.size, scale = min((W - 140) / sz.width, availH / sz.height)
let dw = sz.width * scale, dh = sz.height * scale
let r = NSRect(x: (W - dw) / 2, y: 40, width: dw, height: dh)
NSGraphicsContext.current?.saveGraphicsState()
NSBezierPath(roundedRect: r, xRadius: 56, yRadius: 56).addClip()
src.draw(in: r)
NSGraphicsContext.current?.restoreGraphicsState()
NSColor(red: 0.1, green: 0.07, blue: 0.06, alpha: 1).setStroke()
let frame = NSBezierPath(roundedRect: r, xRadius: 56, yRadius: 56); frame.lineWidth = 10; frame.stroke()
// 見出し
func line(_ t: String, _ y: CGFloat, _ size: CGFloat, _ c: NSColor) {
    let f = NSFont(name: "HiraMinProN-W6", size: size) ?? NSFont.boldSystemFont(ofSize: size)
    let p = NSMutableParagraphStyle(); p.alignment = .center
    NSAttributedString(string: t, attributes: [.font: f, .foregroundColor: c, .paragraphStyle: p])
        .draw(in: NSRect(x: 40, y: y, width: W - 80, height: size * 1.4))
}
line(a[3], H - 250, 104, NSColor(red: 1, green: 0.95, blue: 0.85, alpha: 1))
line(a[4], H - 420, 72, NSColor(red: 0.93, green: 0.82, blue: 0.48, alpha: 1))
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
print("ok", a[2])
