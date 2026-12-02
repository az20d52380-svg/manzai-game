// StageOutfitLook.swift
// 衣装の「中身」（シャツ・ネクタイ・ベスト・柄・上着）。見た目だけ・GameCore 非接触。
// look == nil の衣装（standard・黒紋付・ライバル）は従来どおり首元のマフラーだけ＝見た目は変わらない。

import SwiftUI

enum NeckKind { case none, tie, bow }
enum PatternKind { case none, stripe, check, dots, aloha }

struct OutfitLook {
    var shirt: Color
    var neck: NeckKind = .none
    var neckColor: Color = .black
    var vest: Color? = nil
    var pattern: PatternKind = .none
    var patternColor: Color = .clear
    var jacket: Bool = true      // false=上着なし（胴そのものがシャツ色）
}

/// 胴の上に重ねる：柄 → 上着の前開き（V 字にシャツ）→ ベスト → ネクタイ／蝶ネクタイ。太めに描いて小さい人形でも見分ける。
struct OutfitTorsoOverlay: View {
    let look: OutfitLook
    let w: CGFloat
    let h: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            if look.pattern != .none && (look.jacket || look.pattern == .aloha) { patternLayer }
            if look.jacket { vOpening }
            if let v = look.vest { vestLayer(v) }
            switch look.neck {
            case .none: EmptyView()
            case .tie: tieLayer
            case .bow: bowLayer
            }
        }
        .frame(width: w, height: h, alignment: .topLeading)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: w * 0.42, bottomLeadingRadius: 9,
                                          bottomTrailingRadius: 9, topTrailingRadius: w * 0.42))
    }

    private var patternLayer: some View {
        Canvas { ctx, size in
            if look.pattern == .dots || look.pattern == .aloha {
                let step = size.width * (look.pattern == .dots ? 0.24 : 0.30)
                var row = 0
                var y = step * 0.5
                while y < size.height {
                    var x = step * (row % 2 == 0 ? 0.5 : 1.0)
                    while x < size.width {
                        if look.pattern == .dots {
                            let r = size.width * 0.065
                            ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(look.patternColor))
                        } else {
                            // 小さな花：5枚の花びら
                            let r = size.width * 0.05
                            for k in 0..<5 {
                                let a = Double(k) * 2 * .pi / 5
                                let cx = x + CGFloat(cos(a)) * r * 1.1, cy = y + CGFloat(sin(a)) * r * 1.1
                                ctx.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(look.patternColor))
                            }
                            ctx.fill(Path(ellipseIn: CGRect(x: x - r * 0.5, y: y - r * 0.5, width: r, height: r)), with: .color(.white.opacity(0.85)))
                        }
                        x += step
                    }
                    y += step * 0.85; row += 1
                }
                return
            }
            let lw = max(1.8, size.width * 0.05)
            let step = size.width * (look.pattern == .stripe ? 0.17 : 0.24)
            var p = Path()
            var x = step * 0.5
            while x < size.width { p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: size.height)); x += step }
            if look.pattern == .check {
                var y = step * 0.5
                while y < size.height { p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: size.width, y: y)); y += step }
            }
            ctx.stroke(p, with: .color(look.patternColor), lineWidth: lw)
        }.frame(width: w, height: h)
    }

    private var vOpening: some View {
        Path { p in
            p.move(to: CGPoint(x: w * 0.27, y: 0)); p.addLine(to: CGPoint(x: w * 0.73, y: 0))
            p.addLine(to: CGPoint(x: w * 0.5, y: h * 0.42)); p.closeSubpath()
        }
        .fill(look.shirt)
        .overlay(Path { p in
            p.move(to: CGPoint(x: w * 0.27, y: 0)); p.addLine(to: CGPoint(x: w * 0.5, y: h * 0.42)); p.addLine(to: CGPoint(x: w * 0.73, y: 0))
        }.stroke(YoseColor.sumi, lineWidth: 1.2))
    }

    private func vestLayer(_ c: Color) -> some View {
        Path { p in
            p.move(to: CGPoint(x: w * 0.10, y: 0)); p.addLine(to: CGPoint(x: w * 0.36, y: 0))
            p.addLine(to: CGPoint(x: w * 0.5, y: h * 0.36)); p.addLine(to: CGPoint(x: w * 0.64, y: 0))
            p.addLine(to: CGPoint(x: w * 0.90, y: 0)); p.addLine(to: CGPoint(x: w * 0.90, y: h * 0.80))
            p.addLine(to: CGPoint(x: w * 0.10, y: h * 0.80)); p.closeSubpath()
        }
        .fill(c)
        .overlay(Path { p in
            p.move(to: CGPoint(x: w * 0.10, y: 0)); p.addLine(to: CGPoint(x: w * 0.10, y: h * 0.80))
            p.addLine(to: CGPoint(x: w * 0.90, y: h * 0.80)); p.addLine(to: CGPoint(x: w * 0.90, y: 0))
            p.move(to: CGPoint(x: w * 0.36, y: 0)); p.addLine(to: CGPoint(x: w * 0.5, y: h * 0.36)); p.addLine(to: CGPoint(x: w * 0.64, y: 0))
        }.stroke(YoseColor.sumi, lineWidth: 1.2))
    }

    private var tieLayer: some View {
        ZStack(alignment: .topLeading) {
            Path { p in
                p.move(to: CGPoint(x: w * 0.44, y: h * 0.07)); p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.07))
                p.addLine(to: CGPoint(x: w * 0.60, y: h * 0.34)); p.addLine(to: CGPoint(x: w * 0.5, y: h * 0.42))
                p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.34)); p.closeSubpath()
            }
            .fill(look.neckColor)
            .overlay(Path { p in
                p.move(to: CGPoint(x: w * 0.44, y: h * 0.07)); p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.34))
                p.addLine(to: CGPoint(x: w * 0.5, y: h * 0.42)); p.addLine(to: CGPoint(x: w * 0.60, y: h * 0.34))
                p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.07))
            }.stroke(YoseColor.sumi, lineWidth: 1.2))
            RoundedRectangle(cornerRadius: 2).fill(look.neckColor)
                .overlay(RoundedRectangle(cornerRadius: 2).stroke(YoseColor.sumi, lineWidth: 1.2))
                .frame(width: w * 0.20, height: h * 0.06).offset(x: w * 0.40, y: h * 0.03)
        }
    }

    private var bowLayer: some View {
        let cy = h * 0.075
        return ZStack(alignment: .topLeading) {
            Path { p in
                p.move(to: CGPoint(x: w * 0.5, y: cy))
                p.addLine(to: CGPoint(x: w * 0.25, y: cy - h * 0.06)); p.addLine(to: CGPoint(x: w * 0.25, y: cy + h * 0.06)); p.closeSubpath()
                p.move(to: CGPoint(x: w * 0.5, y: cy))
                p.addLine(to: CGPoint(x: w * 0.75, y: cy - h * 0.06)); p.addLine(to: CGPoint(x: w * 0.75, y: cy + h * 0.06)); p.closeSubpath()
            }
            .fill(look.neckColor)
            .overlay(Path { p in
                p.move(to: CGPoint(x: w * 0.5, y: cy))
                p.addLine(to: CGPoint(x: w * 0.25, y: cy - h * 0.06)); p.addLine(to: CGPoint(x: w * 0.25, y: cy + h * 0.06)); p.closeSubpath()
                p.move(to: CGPoint(x: w * 0.5, y: cy))
                p.addLine(to: CGPoint(x: w * 0.75, y: cy - h * 0.06)); p.addLine(to: CGPoint(x: w * 0.75, y: cy + h * 0.06)); p.closeSubpath()
            }.stroke(YoseColor.sumi, lineWidth: 1.2))
            RoundedRectangle(cornerRadius: 2).fill(look.neckColor)
                .overlay(RoundedRectangle(cornerRadius: 2).stroke(YoseColor.sumi, lineWidth: 1.2))
                .frame(width: w * 0.10, height: h * 0.07).offset(x: w * 0.45, y: cy - h * 0.035)
        }
    }
}
