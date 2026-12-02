// AdMobProvider.swift
// Google AdMob のインタースティシャル（全画面広告）。AdProvider の実装（オーナー決定 12/02：AdMob・ATT は出さない＝非パーソナライズ広告のみ）。
// 【仮】下の App ID / ユニットID は Google 公開のテスト用。本物に差し替える場所：
//   ・ユニットID … この ADMOB_INTERSTITIAL_UNIT_ID（AdMob で作った広告ユニットID）
//   ・アプリID … project.yml の GADApplicationIdentifier（info.properties）（→ xcodegen generate）
//   手順は docs/release/release_checklist.md §5。AdMob のアカウント作成と本物のIDはオーナーの作業。
// 読み込み失敗・表示失敗・時間切れ（5秒）でも必ず completion を呼ぶ（画面が止まらない）。

import Foundation
import UIKit
import GoogleMobileAds

@MainActor
final class AdMobProvider: NSObject, AdProvider, FullScreenContentDelegate {
    /// 【仮】Google 公開のテスト用インタースティシャル広告ユニットID
    static let unitID = "ca-app-pub-3940256099942544/4411468910"
    static let timeout: TimeInterval = 5

    private var ad: InterstitialAd?
    private var loading = false
    private var onDismiss: (() -> Void)?

    /// 起動時に1回：SDK 開始＋最初の広告を事前読み込み。ATT は出さない
    func start() {
        MobileAds.shared.start()
        preload()
    }

    private func makeRequest() -> Request {
        let request = Request()
        let extras = Extras()
        extras.additionalParameters = ["npa": "1"]   // 非パーソナライズ広告のみ
        request.register(extras)
        return request
    }

    private func preload() {
        guard ad == nil, !loading else { return }
        loading = true
        Task { [weak self] in
            let loaded = try? await InterstitialAd.load(with: AdMobProvider.unitID, request: self?.makeRequest() ?? Request())
            guard let self else { return }
            self.loading = false
            self.ad = loaded
        }
    }

    nonisolated func showInterstitial(at placement: AdPlacement, completion: @escaping () -> Void) {
        Task { @MainActor in self.present(completion) }
    }

    private func present(_ completion: @escaping () -> Void) {
        var fired = false
        let finish: () -> Void = { [weak self] in
            guard !fired else { return }
            fired = true
            self?.onDismiss = nil
            completion()
        }
        guard let ad, let root = Self.topViewController() else {
            preload()
            finish()
            return
        }
        self.ad = nil
        ad.fullScreenContentDelegate = self
        onDismiss = { [weak self] in finish(); self?.preload() }
        ad.present(from: root)
        // 表示が始まらないまま固まった時の保険（表示中は閉じるまで待つので、開始前だけ見張る）
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.timeout) { [weak self] in
            if root.presentedViewController == nil { self?.onDismiss?() }
        }
    }

    private static func topViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first { $0.activationState == .foregroundActive }
        var top = scene?.keyWindow?.rootViewController
        while let next = top?.presentedViewController { top = next }
        return top
    }

    // MARK: FullScreenContentDelegate
    nonisolated func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        Task { @MainActor in self.onDismiss?() }
    }
    nonisolated func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        Task { @MainActor in self.onDismiss?() }
    }
}

enum AdSetup {
    /// 本物の広告を使うか：UIテスト・MZ_ 環境変数つき起動・XCTest 実行中は使わない（テストを遅くしない）
    static var useRealAds: Bool {
        let env = ProcessInfo.processInfo.environment
        if env["XCTestConfigurationFilePath"] != nil { return false }
        if env.keys.contains(where: { $0.hasPrefix("MZ_") }) { return false }
        if CommandLine.arguments.contains(where: { $0.contains("UITest") || $0.hasPrefix("-MZ") }) { return false }
        return true
    }

    @MainActor static func configure() {
        guard useRealAds else { return }
        let p = AdMobProvider()
        p.start()
        AdGate.shared.provider = p
    }
}
