# 実機クラッシュ危険の点検 (2026-12-02)

## 要点
- 強制アンラップ・try!・as!・添字・0除算・保存の読み込みを grep で点検。危険な物はほぼ全て既に守られていた。
- 直したのは1件（TournamentResultView の `results.last!`）。挙動は変わらない。
- 保存の読み込みは try? / do-catch で、壊れたデータは退避して新規開始（落ちない）。

## §1 直した物
- TournamentResultView.swift: `summary.results.last!` を `?? StageResult(name:"",passed:false,prize:0)` に。空の時に落ちる経路は今は無い（pump のガード済み）が、将来の呼び出しに備えた。

## §2 直さず残した物と理由
- GameSession.swift 2136 `try!`: `#if DEBUG`（2006〜2170行）内の自己診断のみ。製品には入らない。
- LateWork.swift `max{...}!`: 直前の `!s.netas.isEmpty` ガードで安全。
- JudgeTalk.fill の `vocab[nil]!`: 固定の定数辞書。
- FinalsBroadcastIntro.swift 211 `parts[0]`: judges は固定7名（空白区切りの定数）で安全。別セッションが未コミット編集中のため触らず。
- 剰余の `% count`: 全て非空の定数配列か空ガード済み（mix は非負）。livingInterval=4 既定で0除算なし。
- 除外ファイル（StageOutfit/GachaState/CharacterAvatars/FinalsPresentationView/FinalistAnnounceView/FaceArt）は未点検。
- タイマー・Task は 125 箇所あり、個別精査はしていない（stale_timer_audit_1115 で対応済みの世代管理あり）。
