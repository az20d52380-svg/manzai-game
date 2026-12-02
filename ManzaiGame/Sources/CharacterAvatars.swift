// CharacterAvatars.swift
// 手続き生成の顔グラ（View層のみ・golden非干渉）。パワプロ・サクセスの文法＝会話や採点で
// 「誰が言っているか／誰が点を出したか」を顔で見せる。イラスト導入までの顔写真の席。
// 髪型・髪色・眼鏡・髭・襟色の組み合わせで 俺/谷口/審査員7人 を描き分ける。数値は全て【仮】。

import SwiftUI

// MARK: 顔のパーツ定義

enum HairStyle {
    case short      // 短髪（上半分ドーム）
    case long       // ロング（ドーム＋両サイド垂れ）
    case bun        // シニヨン（ドーム＋頭頂のお団子）
    case allback    // オールバック（薄い上弧）
    case bowl       // マッシュ（深いドーム＝谷口）
}

struct FaceSpec {
    var skin = Color(hex: 0xFFDFC2)
    var hair: HairStyle = .short
    var hairColor = Color(hex: 0x3A3350)
    var glasses = false
    var beard = false
    var collar = Color(hex: 0x8E86A0)   // 襟＝服の色（審査員は重視軸の色）
}

// MARK: 顔グラ本体

/// 丸顔＋髪＋目（点2つ）＋任意の眼鏡/髭＋襟。size 一辺の正方形に収まる。
struct CharacterFace: View {
    let spec: FaceSpec
    var size: CGFloat = 56
    /// 顔画像（Assets の Faces）。あればコード描きの代わりにこちらを出す。
    var art: String? = nil

    var body: some View {
        if let art { FaceArtImage(name: art, size: size) } else { drawn }
    }

    @ViewBuilder private var drawn: some View {
        let faceR = size * 0.78
        ZStack {
            // 襟（顔の下の服・台形っぽく）
            UnevenRoundedRectangle(topLeadingRadius: size * 0.20, bottomLeadingRadius: size * 0.06,
                                   bottomTrailingRadius: size * 0.06, topTrailingRadius: size * 0.20)
                .fill(spec.collar)
                .frame(width: size * 0.72, height: size * 0.30)
                .offset(y: size * 0.38)
            // 顔
            Circle().fill(spec.skin)
                .frame(width: faceR, height: faceR)
                .offset(y: -size * 0.04)
                .overlay {
                    // 目（左右の点。顔グラの生命線＝これで「人」になる）
                    HStack(spacing: faceR * 0.30) {
                        Circle().fill(Color(hex: 0x2C2740)).frame(width: faceR * 0.085, height: faceR * 0.085)
                        Circle().fill(Color(hex: 0x2C2740)).frame(width: faceR * 0.085, height: faceR * 0.085)
                    }
                    .offset(y: faceR * 0.04)
                }
                .overlay { hairView(faceR: faceR).offset(y: -size * 0.04) }
                .overlay {
                    if spec.glasses {
                        HStack(spacing: faceR * 0.10) {
                            Circle().stroke(Color(hex: 0x2C2740), lineWidth: 1.6)
                                .frame(width: faceR * 0.30, height: faceR * 0.30)
                            Circle().stroke(Color(hex: 0x2C2740), lineWidth: 1.6)
                                .frame(width: faceR * 0.30, height: faceR * 0.30)
                        }
                        .overlay(Rectangle().fill(Color(hex: 0x2C2740)).frame(width: faceR * 0.12, height: 1.6))
                        .offset(y: faceR * 0.02)
                    }
                    if spec.beard {
                        // 顎髭（下弧）
                        Circle().trim(from: 0.08, to: 0.42)
                            .stroke(spec.hairColor, style: StrokeStyle(lineWidth: faceR * 0.14, lineCap: .round))
                            .frame(width: faceR * 0.86, height: faceR * 0.86)
                            .offset(y: -size * 0.02)
                    }
                }
        }
        .frame(width: size, height: size)
        .background(Circle().fill(.white).frame(width: size * 1.0, height: size * 1.0))
        .clipShape(Circle())
    }

    @ViewBuilder private func hairView(faceR: CGFloat) -> some View {
        switch spec.hair {
        case .short:
            Circle().fill(spec.hairColor)
                .mask(alignment: .top) { Rectangle().frame(height: faceR * 0.42) }
        case .bowl:
            Circle().fill(spec.hairColor)
                .mask(alignment: .top) { Rectangle().frame(height: faceR * 0.52) }
        case .long:
            ZStack {
                Circle().fill(spec.hairColor)
                    .mask(alignment: .top) { Rectangle().frame(height: faceR * 0.45) }
                HStack {
                    Capsule().fill(spec.hairColor).frame(width: faceR * 0.16, height: faceR * 0.72)
                    Spacer()
                    Capsule().fill(spec.hairColor).frame(width: faceR * 0.16, height: faceR * 0.72)
                }
                .frame(width: faceR * 1.02)
                .offset(y: faceR * 0.08)
            }
        case .bun:
            ZStack(alignment: .top) {
                Circle().fill(spec.hairColor)
                    .mask(alignment: .top) { Rectangle().frame(height: faceR * 0.40) }
                Circle().fill(spec.hairColor)
                    .frame(width: faceR * 0.30, height: faceR * 0.30)
                    .offset(y: -faceR * 0.12)
            }
        case .allback:
            Circle().fill(spec.hairColor)
                .mask(alignment: .top) { Rectangle().frame(height: faceR * 0.26) }
        }
    }
}

// MARK: プリセット（俺・谷口・審査員7人）

enum FaceCatalog {
    /// 俺（ツッコミ・青）
    static let ore = FaceSpec(hair: .short, hairColor: Color(hex: 0x40394F), collar: Color(hex: 0x4A7BE8))
    /// 谷口（ボケ・朱・マッシュ）
    static let taniguchi = FaceSpec(hair: .bowl, hairColor: Color(hex: 0x2E2838), collar: Color(hex: 0xF0533E))

    /// 女性版（仮の色替え＝髪型 .long/.bun・襟の色。ComboKind で引く）
    static let oreFemale = FaceSpec(hair: .long, hairColor: Color(hex: 0x40394F), collar: Color(hex: 0x8A7BE8))
    static let taniguchiFemale = FaceSpec(hair: .bun, hairColor: Color(hex: 0x2E2838), collar: Color(hex: 0xF07FA0))
    static func ore(for kind: ComboKind) -> FaceSpec { kind.meIsFemale ? oreFemale : ore }
    static func taniguchi(for kind: ComboKind) -> FaceSpec { kind.partnerIsFemale ? taniguchiFemale : taniguchi }

    /// 審査員（judge_design の7人・重視軸の色を襟に）
    static func judge(_ name: String) -> FaceSpec {
        switch name {
        case "音羽 ルリ":     return FaceSpec(hair: .long, hairColor: Color(hex: 0x6E4358), collar: Theme.cChara)
        case "白波 剛":       return FaceSpec(hair: .short, hairColor: Color(hex: 0x23202E), collar: Theme.cExpr)
        case "卯月 走太":     return FaceSpec(hair: .short, hairColor: Color(hex: 0x7A5638), collar: Theme.cIdea)
        case "花園 千代":     return FaceSpec(hair: .bun, hairColor: Color(hex: 0xD8D4DC), collar: Theme.verm)
        case "目白 慧":       return FaceSpec(hair: .short, hairColor: Color(hex: 0x2C2740), glasses: true, collar: Theme.cIdea)
        case "神楽坂 とんぼ": return FaceSpec(hair: .long, hairColor: Color(hex: 0xC8A44E), collar: Theme.cMental)
        case "天堂寺 銀郎":   return FaceSpec(hair: .allback, hairColor: Color(hex: 0xC8C4CE), beard: true, collar: Theme.cSense)
        default:              return FaceSpec()
        }
    }

    /// 決勝の司会（黒の衣装・オールバック）
    static let mc = FaceSpec(hair: .allback, hairColor: Color(hex: 0x2A2530), collar: Color(hex: 0x23202B))

    /// 会話の話者名→顔（俺/谷口/司会以外は汎用）
    static func speaker(_ name: String?) -> FaceSpec {
        switch name {
        case "谷口": return taniguchi(for: Names.kind)
        case nil, "俺": return ore(for: Names.kind)
        case FinalsMC.name: return mc
        default: return judge(name ?? "")   // 審査員の名前なら審査員の顔、それ以外は汎用
        }
    }
}


// MARK: 顔画像（1人1枚の SVG→Assets）

/// 256x256 の顔画像を丸枠に出す。頭が中央よりやや上なので、拡大して顔を枠の中央へ寄せる。
struct FaceArtImage: View {
    let name: String
    var size: CGFloat = 56
    var body: some View {
        Image(name).resizable().scaledToFill()
            .frame(width: size, height: size)
            .scaleEffect(1.12, anchor: UnitPoint(x: 0.5, y: 0.40))
            .background(Color.white)
            .clipShape(Circle())
            .accessibilityHidden(true)
    }
}

/// 組名から二人の顔を小さな丸で並べる（画像が無い組・自組は何も出さない）。
struct ComboFacePair: View {
    let comboName: String
    var isSelf = false
    var size: CGFloat = 28
    var body: some View {
        // 自組は俺と相方の顔（12/02：他の組だけ顔があり自組の行が空いて見えた）
        if let pair = isSelf ? (FaceArt.player(isPartner: false, kind: Names.kind), FaceArt.player(isPartner: true, kind: Names.kind)) : FaceArt.rival(comboName) {
            HStack(spacing: -size * 0.18) {
                FaceArtImage(name: pair.0, size: size).overlay(Circle().stroke(YoseColor.washi, lineWidth: 1.5))
                FaceArtImage(name: pair.1, size: size).overlay(Circle().stroke(YoseColor.washi, lineWidth: 1.5))
            }
        }
    }
}
