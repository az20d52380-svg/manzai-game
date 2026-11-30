# 週イベント棚卸し 11/30 v0（芸歴の時期別に出し分ける設計の前準備）

コード・golden は未変更。調べた物：GameCore/Sources/GameCore/ChoiceEvent.swift、ManzaiGame/Sources/GameSession.swift（rollWeeklyRandomEvent / weeklyExtraGate）、ChoiceEventData.swift、tools/sim_career.py・check_config_sync.py、docs/playtest_late_1107.md・late_game_content_v0.md・late_game_events_draft_1107.md。
時期の定義：若手＝1〜5年目／中堅＝6〜10年目／ベテラン＝11〜15年目。**ゲート中の `week` は「年内の週」（第1週＝4月・4週で1か月）**＝`week>=20` 等は2年目以降は常に真になり、年数の絞りにはならない（年の絞りは `year` を使う GameSession 側の追加ゲートだけ）。「時期の向き」列は発火条件から私が仮に判定したもの（未確定）。

## §1 いまあるイベントの一覧（実装済み 35種）

### 1-A 週次ランダム抽選プール（25種・各1回制・UI乱数＝golden非対象）
| イベント | 時期の向き | 人物 | 発火条件 | 効果の幅（A / B） |
|---|---|---|---|---|
| brokeDrinkingInvite 行けない飲み会 | 若手（金欠帯） | 先輩・同期 | 所持金<5万・相性<上限 | A 金-4000/相性+1/メンタル+1 ／ B 発想+1/メンタル-1 |
| senpaiMeishi 先輩の名刺 | 若手〜中堅 | 先輩 | 所持金<20万・知名度<50 | A 華+1/知名度+2/メンタル-1 ／ B 体力+15/メンタル+1/相性+1 |
| peerFoldedChair 畳んだコンビの椅子 | どこでも | 同期 | 年内week>=20 | A 知名度+2/体力-10/メンタル-1 ／ B メンタル+1/相性+1 |
| lineupTop 香盤表の一番上 | 若手 | 劇場 | 知名度<20 | フレーバー（効果なし） |
| greenroomSilentTen 楽屋で無言の十分 | 若手 | 相方 | 相性8〜14 | フレーバー |
| lastTrainReview 終電までの反省会 | 若手 | 相方 | 知名度<20 | A メンタル-2/体力-5/低い方+2 ／ B 体力+5/メンタル+1/相性+1/金-800 |
| luckyThirdLine 三行目を一度で | どこでも | 相方 | 体力80+・連敗なし・大会2〜4週前 | フレーバー |
| wroteOneTonight 書けた一本 | どこでも | 相方 | 持ちネタあり | A 発想+2/表現+1/体力-15 ／ B 体力+5/メンタル+1/翌週ネタ合わせUP |
| photoShootOffer 撮られる仕事 | 中堅寄り | 事務所 | 知名度20〜50 | A 華+2/知名度+1/金+1万/体力-5/その週稽古不可 ／ B 低い方+1 |
| kouhaiInvite 後輩の誘い | 若手〜 | 後輩 | 所持金2万+・2年目以降か1年目week24+ | A 金-8000/華+1/メンタル+1 ／ B 華-1/メンタル-1/体力+5 |
| senpaiAllNight 先輩の朝まで | どこでも | 先輩 | 体力40+・本番の前週でない | A センス+1/メンタル+1/体力-15 ／ B なし |
| stageCrewChairs 片付けの手伝い | 若手 | 劇場スタッフ | 年内week>=8 | A 知名度+1/体力-10 ／ B 体力+5 |
| writerPostcards ハガキの仕分け | 若手〜中堅 | 放送作家 | 知名度10+・所持金<20万 | A 金+1.5万/発想+1/体力-10 ／ B 相性+1 |
| doukiJointLive 同期からの誘い | 若手 | 同期 | week16+・知名度<40・所持金2万+ | A 知名度+2/金-1万/体力-10 ／ B 相性+1 |
| baitoInventory 棚卸しの夜 | 若手 | バイト先 | 所持金<15万・バイト3回以上 | A 金+2万/体力-15 ／ B 表現+1 |
| homecomingCall 母からの電話 | どこでも | 家族（母） | week38+・3週以内に本番なし | A 体力+15/メンタル+1/金-1.2万 ／ B 表現+1/メンタル-1 |
| regularFanOranges いつものお客さん | 若手〜中堅 | 常連客 | 知名度15+ | A 華+1/知名度+1/金-5000 ／ B なし |
| officeTicketQuota ライブのチケット | 若手 | 事務所 | 知名度<30 | A 知名度+1/体力-10 ／ B 金-6000/表現+1 |
| summerFestivalGig 夏祭りの営業 | どこでも | 営業先 | week14〜20・体力40+・本番の前週でない | A 金+1.2万/知名度+1/体力-15 ／ B 体力+10/メンタル+1 |
| doukiOnTV 同期がテレビに出た夜 | 若手〜中堅 | 同期 | week20+・知名度<30 | A センス+1/メンタル-1 ／ B 体力+10/メンタル+1/金-1000 |
| theaterRenovation 劇場の改装 | 若手〜中堅 | 劇場 | week12+・知名度<40 | A 知名度+2/金-8000/体力-10 ／ B 表現+1/体力-5 |
| classmateInAudience 同級生が客席に | 若手 | 同級生 | week10+・知名度5+ | A 知名度+1/メンタル+1/体力-10 ／ B 相性+1/体力+5 |
| partnerFever 相方の熱 | どこでも | 相方 | week6+・体力<50 | A 相性+2/金-2000/体力-5 ／ B 表現+1 |
| lostNotebook なくしたノート | どこでも | ひとり | week10+・持ちネタあり | A メンタル+1/体力-10/金-1500 ／ B 発想+1/メンタル-1 |
| yearEndLive 年末のライブ | どこでも | 打ち上げ | week33〜36（12月） | A センス+1/知名度+1/金-5000/体力-10 ／ B 相性+1/メンタル+1/金-1500 |
| (regularEmployment 正社員の話) | 廃止 | — | isWeeklyRandom=false（10/15 オーナー決定）。Codable 互換でケースだけ残置 | — |

### 1-B 確定発火（10種・抽選しない）
| イベント | 時期の向き | 人物 | 発火条件 | 効果 |
|---|---|---|---|---|
| justLostRehearsal 負けた日の稽古場 | どこでも | 相方 | 大会に負けた日 | A 弱い4技能+2/メンタル-2/体力-10 ／ B 体力+15/メンタル+2 ／ C 相性+2/金-1500 |
| styleTalk 型を捨てる相談 | どこでも | 相方 | 連敗3以上（1キャリア約6回） | A 発想+2/表現-1/相性-2 ／ B 表現+2/相性+1/メンタル-1 |
| justPassedFork 通った日の分かれ道 | どこでも | 相方 | 通過直後・本番まで3週以上 | A 知名度+3/体力-15/メンタル-1 ／ B 低い方+1/相性+1 |
| preTournamentEve 前夜の一本 | どこでも | 相方 | 本番の前週・格の高い大会 | A 表現+1 ／ B 体力+10/メンタル+1 |
| tsuukaBreak 慣れの外し方 | 若手 | 相方 | 相性が初めて15に到達（一発化） | A センス+2/相性-1/体力-10 ／ B 表現+2/相性+1 |
| earlyFormality まだ敬語の残る間 | 若手（1年目限定） | 相方 | 1年目week<15・相性低い | A 相性+2/体力-15 ／ B 体力+10/メンタル+1 |
| namelessReservationSlip 名前の無い予約票 | 若手 | 劇場 | 相性8+・大会2〜5週前 | フレーバー |
| taniguchiShortJob 谷口の耳寄りな話 | 若手 | 相方 | 所持金<10万・相性8+・3週内に大会なし | A 金+15万/体力-15 ／ B メンタル-1/相性+1 |
| riftWarning 会わない週が続いた | どこでも | 相方 | 離れ警告が初めて立った週の次週・キャリア1回 | A rift-30/体力-10 ／ B なし |
| weekendInvite 先輩の誘い | どこでも | 先輩・後輩 | 別乱数 inviteRate=4%/週末（variants あり） | A 金-5000/体力-10/メンタル+1(+発想) ／ B なし |

### 1-C 下書き（未実装）
E1〜E20（late_game_content_v0 §2・6年目以降）／N1〜N20（late_game_events_draft_1107・11年目以降）。**ChoiceEvent.swift に case は未追加**（grep で確認）。時期分けは §3。

## §2 回数の上限の仕組みと変える時に触るファイル

仕組み
- 抽選：GameSession.rollWeeklyRandomEvent。確定発火が無い自由週に毎週 `uiEventRng` で `weeklyEventRate`（0.12）を引き、当たったら「発火帯に入っていて未発火の候補」から1本。
- 上限は3重：①`weeklyEventCap=15`（キャリア通算の発火数 `weeklyEventFiredCount`）②`firedWeeklyEvents`＝各イベント1キャリア1回（セーブに載る）③候補プール＝isWeeklyRandom の25種＋帯ゲート。
- 実測（playtest_late_1107）：発生数は1年目6.5→2年目4.4→3年目2.9→4年目1.0→5年目0.2→6年目以降0。
- **cap を 15→30 にするだけでは足りない**：プールが25種・各1回制＝新種類を足さないと通算25回が天井（帯ゲートで実質もっと少ない）。時期別にするなら「cap を年ごとの小枠に変える」＋「時期の帯に合う新イベントを足す」の2点セット。

GameCore（規律A）に関わるか
- 抽選は UI 乱数（`uiEventRng`）＝runner の乱数列と別＝**golden 非対象・乱数の消費順に影響しない**。効果は EventEffect のみ（RandomSource 非呼び出し）。
- ただし定数は GameCore の GameConfig（weeklyEventCap/weeklyEventRate）にあり、Python 正典 sim_career.py（APP_EVENT_CAP・EVENT_RATE）と check_config_sync.py で一致検査される＝**定数を変えるなら Swift と Python を同時に変える**必要がある。late_game_content_v0 §1 は「cap・乱数に触るので規律A・golden 再測」と書くが、コード上 golden の乱数列は動かない（再測が要るのは帯・勝率への影響の sim 実測。gen_golden 差分の有無は要確認）。

変える時に触るファイル
| 目的 | ファイル |
|---|---|
| cap を年別小枠に／年数比例に | GameCore/Sources/GameCore/GameConfig.swift（weeklyEventCap・新定数）／ManzaiGame/Sources/GameSession.swift（rollWeeklyRandomEvent の guard、weeklyEventFiredCount の年別化。セーブ項目を足すなら Codable 互換） |
| Python 側の同期 | tools/sim_career.py（APP_EVENT_CAP・`a["count"]` の分岐・APP_POOL/`_app_band`）／tools/check_config_sync.py（"weeklyEventCap" 行・新定数を足す） |
| 新イベントの追加 | GameCore/Sources/GameCore/ChoiceEvent.swift（ChoiceEventKind の case・isWeeklyRandom・choices・weeklyBandFireable）／ManzaiGame/Sources/ChoiceEventData.swift（本文・ラベル・EventScene）／GameSession.weeklyExtraGate／sim 側 `_app_band`・`_others_apply` |
| 時期の絞り | 年を見るゲートは GameSession.weeklyExtraGate（kouhaiInvite の `year>=2` が先例）。GameCore 側 weeklyFireable は引数に year が無い＝時期別にするなら引数追加か GameSession 側で処理 |
| 実測の足場 | tools/exp_late_event_cap_1107_v0.py（枠の案1〜3）・exp_event_reach_relax_v0.py（cap25）・docs/event_cap_measure_v0.md |

実測の要点（late_game_content_v0 §1・§4。本日は再測していない）
- 6年目以降の枠 年0/2/3/4 回で、決勝到達 37.3→51.3/52.2/50.4%、解散 11.9→5.5/3.4/2.3%、初優勝 2.1→3.2/4.2/4.9%。案2（年3回）推奨。実発火は案3でも年約3.3回。
- 新イベントの効果をお金寄りにしない（模型はお金+1.5万を含む）。§4 の3問（年何回／判定なしの営業・単独ライブ／お金が増える選択肢は4分の1まで）は未回答。
- 12年目は4〜10月の約28週に大会が無い＝イベントでなく大会側の論点（§3 の V1〜V4）。playtest_late_1107 では表示の崩れは無し。

## §3 すでにある下書き20本の時期分け

### E1〜E20（「6年目以降」＝中堅＋ベテランの前提）
| 本 | 内容 | 時期の向き | 人物 |
|---|---|---|---|
| E1 後輩の相談 | バイトと稽古で迷う | 中堅 | 後輩（村瀬） |
| E2 後輩に抜かれる | 後輩が先に決勝 | 中堅 | 後輩 |
| E3 先輩が売れる | 先輩がテレビに | どこでも | 先輩（野々村） |
| E4 先輩が辞める | 引退 | 中堅〜ベテラン | 先輩 |
| E5 実家からの電話 | 帰省の誘い | どこでも | 家族（母） |
| E6 親の体調 | 病院の付き添い | ベテラン寄り | 家族（父） |
| E7 同期の解散 | 同期が解散 | どこでも | 同期（石黒） |
| E8 同期の再結成 | 新しい相方 | どこでも | 同期 |
| E9 初めての会議室 | テレビの一言コーナー | 中堅 | 制作（岡部） |
| E10 編集で消えた場面 | 放送でほぼ映らず | 中堅 | 相方 |
| E11 昔のネタの依頼 | 古いネタの再演 | ベテラン | 劇場（大塚） |
| E12 ネタ帳が一冊分 | 古いノート | ベテラン | 相方 |
| E13 階段で息が切れる | 体の衰え | ベテラン | 相方 |
| E14 健康診断の結果 | 数値が悪い | ベテラン | 相方 |
| E15 劇場の若い客 | 客層の変化 | 中堅〜ベテラン | 常連（白井） |
| E16 中堅の肩書き | 事務所が「中堅」扱い | 中堅（入口） | 事務所（中条） |
| E17 長い休みの提案 | 三日休む | どこでも | 相方 |
| E18 事務所の新しい契約 | 条件更新 | 中堅〜ベテラン | 事務所 |
| E19 劇場の閉館 | 古い劇場が閉まる | ベテラン | 劇場（大塚） |
| E20 十年目の写真 | 結成の写真 | 中堅の終わり（10年目） | 相方 |
集計（私の判定）：中堅 5〜6／ベテラン 5〜6／どこでも 6〜7。下書き自身は「6年目以降・原則1回」と書くだけで年の範囲を持たない＝そのままだと6〜15年目に均等に出る。

### N1〜N20（「11年目以降」＝ベテラン）
- N1〜N16（一般・全てベテラン）：N1 小さな取材（雑誌）／N2 ラジオの代役／N3 小学校の公演／N4 若手大会の審査員／N5 稽古場の更新／N6 声がかすれる／N7 客席が空いた日／N8 谷口のナレーション／N9 ファンレター／N10 商店街の店主／N11 定食屋の前で（野々村）／N12 年末の事務所の幹事／N13 新しい衣装／N14 会社の新人研修／N15 配信ライブの提案／N16 倉庫から出てきた録音。
- N17 王者の重圧（優勝直後の年）／N18 王座を失った翌年／N19 連覇中の年の予定／N20 受付の学生に聞かれる＝ベテラン・**優勝を1度でも経験した人のみ**。
- 人物：真壁（記者）・中条（事務所）・大塚（劇場）・岡部（制作）・野々村・谷口・店主・学生。家族・同期・後輩は E 側が受け持ち、N は仕事・地域・体の話が中心。
- お金が増える選択肢は N2・N3・N8・N15 の4本のみ（全体の4分の1以内の方針）。

## §4 時期ごとの数の偏り

実装済み35種（私の判定・概数）：
| 時期 | 若手 | 中堅 | ベテラン | どこでも |
|---|---|---|---|---|
| 抽選プール25 | 約9（lineupTop・greenroom・lastTrain・brokeDrinking・officeTicket・doukiJointLive・stageCrew・baito・classmate） | 約1（photoShoot）＋若手〜中堅 6（meishi・kouhai・writer・regularFan・doukiOnTV・theaterReno） | **0** | 約9（peerChair・luckyThird・wrote・senpaiAllNight・homecoming・summerFestival・partnerFever・lostNotebook・yearEndLive） |
| 確定10 | 4（tsuuka・earlyFormality・nameless・taniguchi） | 0 | 0 | 6（justLost・styleTalk・passFork・eve・rift・weekendInvite） |

- **ベテラン専用は0本・中堅専用も1本のみ**。専用でなくても金・知名度の帯が若手向け（所持金<5〜20万・知名度<20〜40）で、ベテランに上がると帯から外れ候補がほぼ無くなる。
- 最大の要因は「1回制＋cap」で、5年目までに15回を使い切る＝6年目以降は0（実測）。
- 下書き40本（E20＋N20）を足すと中堅 約6・ベテラン 約25・どこでも 約7＝**今度は中堅が薄くベテランが厚い**。時期別に出し分けるなら中堅向け（6〜10年目）の新規が15本前後足りない計算（目安）。
- 年あたり回数は現行：若手 6.5→0.2（急落）／中堅 0／ベテラン 0。late_game_content §1 の推奨は6年目以降 年3回前後（実発火）。

## §5 次に決める材料
1. 時期別の枠：年ごとの小枠（例：若手 年4・中堅 年3・ベテラン 年3）か、通算 cap 引き上げ＋時期タグでプールを絞るか。
2. 時期タグの持たせ方：GameSession.weeklyExtraGate の `year` ゲート（先例あり）か、GameCore の weeklyFireable に year を足す（API 変更・sim と check_config_sync の同期が増える）か。
3. 中堅向け新規の本数と、既存の若手向けを年数で上限にするか（lineupTop・greenroom は若手のみ等）。
4. late_game_content_v0 §4 の3問は未回答のまま。
