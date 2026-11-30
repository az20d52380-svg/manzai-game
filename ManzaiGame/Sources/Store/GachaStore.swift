// GachaStore.swift
// 衣装ガチャの持ち物の保存。ゲームのセーブとは別キー（周回リセットで消さない）。端末の UserDefaults ＋ iCloud（NSUbiquitousKeyValueStore）で機種変更でも残す。
// iCloud が使えない時（オフ・未署名の検証ビルド）は端末内のみ。

import Foundation

@MainActor
final class GachaStore: ObservableObject {
    static let shared = GachaStore()
    static let key = "gacha_state_v1"
    static let brokenKey = "gacha_state_v1.broken"
    static let brokenKey2 = "gacha_state_v1.broken2"

    @Published private(set) var state: GachaState
    private let defaults: UserDefaults
    private let cloud: NSUbiquitousKeyValueStore?

    init(defaults: UserDefaults = .standard, useCloud: Bool = true) {
        self.defaults = defaults
        self.cloud = useCloud ? NSUbiquitousKeyValueStore.default : nil
        let local = defaults.data(forKey: Self.key)
        // 端末の保存が読めない時は、次の persist で上書きして購入の台帳ごと消さないよう、元のデータを別キーへ退避する（2枠）（save_compat_audit_1108）
        // 退避は2枠：最新を .broken、1つ前を .broken2 に（先に退避したゴミで後の本物の台帳を救えなくならないように・candidate_review_1110c 中）
        if let local, (try? JSONDecoder().decode(GachaState.self, from: local)) == nil {
            if let prev = defaults.data(forKey: Self.brokenKey), prev != local { defaults.set(prev, forKey: Self.brokenKey2) }
            defaults.set(local, forKey: Self.brokenKey)
        }
        var s = Self.decode(local)
        if let c = cloud, let d = c.data(forKey: Self.key) { s = s.merged(with: Self.decode(d)) }
        state = s
        if let c = cloud {
            NotificationCenter.default.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
                                                   object: c, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.pullFromCloud() }
            }
            c.synchronize()
        }
    }

    private static func decode(_ data: Data?) -> GachaState {
        guard let data, var s = try? JSONDecoder().decode(GachaState.self, from: data) else { return GachaState() }
        if s.totalPulls == 0 && s.freeTickets == 0 { s.freeTickets = 1 }   // 一度も回していない既存データにも「はじめての1回」分を渡す
        return s
    }

    private func pullFromCloud() {
        guard let c = cloud, let d = c.data(forKey: Self.key) else { return }
        let merged = state.merged(with: Self.decode(d))
        if merged != state { state = merged; persist() }
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: Self.key)
        cloud?.set(data, forKey: Self.key)
        cloud?.synchronize()
    }

    /// 状態を変えて保存する唯一の入口
    @discardableResult
    func mutate<T>(_ body: (inout GachaState) -> T) -> T {
        var s = state
        let r = body(&s)
        state = s
        persist()
        return r
    }

    /// 持っているか（黒紋付は広告カットの購入に付く）
    func owns(_ o: StageOutfit) -> Bool {
        if o == .kuromontsuki { return StoreManager.shared.isAdFree }
        return state.owns(o)
    }

    // 画面から使う操作
    func pull(count: Int) -> [PullResult] {
        var g = SystemRandomNumberGenerator()
        return mutate { s in (0..<count).compactMap { _ in s.pullOne(&g) } }
    }
    /// 旧版の台帳への付与（テスト・移行用。新しい購入は purchaseAndPull）
    func credit(txID: String, count: Int) { mutate { $0.credit(txID: txID, count: count) } }
    /// 無料の券で1回（券が無ければ空）。有料の券は残高にしないので、ここでは有料分に触れない
    func pullFree() -> [PullResult] {
        var g = SystemRandomNumberGenerator()
        return mutate { s in s.freeTickets > 0 ? (s.pullOne(&g).map { [$0] } ?? []) : [] }
    }
    /// 購入の取引を1度だけ引く（引いたら保存してから呼び元が finish する）。引いたら true
    @discardableResult
    func purchaseAndPull(txID: String, count: Int) -> Bool {
        var g = SystemRandomNumberGenerator()
        return mutate { $0.purchaseAndPull(txID: txID, count: count, &g) } != nil
    }
    /// まだ見せていない購入の結果を取り出す（落ちた後の再起動・別画面で届いた購入）
    func takeUnseen() -> [PullResult] { mutate { $0.takeUnseen() } }
    /// 旧版の未開封（買って残っていた分）を有料分だけで引く
    func openLegacyPaid() -> [PullResult] {
        var g = SystemRandomNumberGenerator()
        return mutate { $0.openLegacyPaid(&g) }
    }
    func claimLogin(today: String = GachaState.dayKey()) -> Bool { mutate { $0.claimLogin(today: today) } }
    func exchangeShards(for o: StageOutfit) -> Bool { mutate { $0.exchangeShards(for: o) } }
    func exchangePity(for o: StageOutfit) -> Bool { mutate { $0.exchangePity(for: o) } }
}
