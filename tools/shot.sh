#!/bin/bash
# 目視の1枚撮り（iPhone 17 だけ）。環境変数がアプリに届いたかを確かめてから撮る。
#   tools/shot.sh <出力.png> <待ち秒> KEY=VAL ...   例: tools/shot.sh /tmp/a.png 12 MZ_UI=event MZ_EV=0053
#   APP=<自分の .app> を付けると撮る直前に入れ直す（別のセッションのテストが自分のビルドで上書きした後でも撮れる）
# 背景（12/01 定期・キュー694）：simctl launch の SIMCTL_CHILD_ 環境変数が届かない起動が時々あり、その時アプリは
# 本物のセーブを復元するか新規の週の画面になり、別の画面（所持金が違う）を撮ってしまう。11/19 の「真っ白・札が出ない」もこれ。
# アプリ（DEBUG）が .task の頭で Caches/mz_env.txt に「pid MZ_UI」を書く＝起動の pid と MZ_UI が一致した時だけ OK。
# 一致しなければ撮り直す（最大3回）。縮小（600px）まで行う。--console-pty は受け側を kill すると次の起動が崩れるので使わない。
set -u
OUT=$1; WAIT=$2; shift 2
SIM=E5D11233-FE99-429F-A55C-8B0FA5793568
BID=com.manzaigame.app
envs=(); want=-
for kv in "$@"; do envs+=("SIMCTL_CHILD_$kv"); [[ $kv == MZ_UI=* ]] && want=${kv#MZ_UI=}; done
# 別のセッションが同じ sim で xcodebuild（test/build）を回している間は、アプリを入れ直され・起動されて取り合いになる
# （12/01 定期で実際に起きた＝撮った画が別のビルド・環境変数なしの起動だった）。終わるまで最大10分待つ。
busy() { pgrep -f "xcodebuild.*$SIM" >/dev/null; }
for _ in $(seq 60); do busy || break; echo "別の xcodebuild が iPhone 17 を使用中＝待つ" >&2; sleep 10; done
busy && { echo "NG：別の xcodebuild が10分たっても終わらない（撮らない）" >&2; exit 2; }
for try in 1 2 3; do
  [[ -n "${APP:-}" ]] && xcrun simctl install "$SIM" "$APP"
  xcrun simctl terminate "$SIM" "$BID" 2>/dev/null; sleep 2
  F="$(xcrun simctl get_app_container "$SIM" "$BID" data)/Library/Caches/mz_env.txt"   # 入れ直しで置き場が変わることがある＝毎回取り直す
  rm -f "$F"
  pid=$(env ${envs[@]+"${envs[@]}"} xcrun simctl launch "$SIM" "$BID" | awk '{print $NF}')
  sleep "$WAIT"
  got=$(cat "$F" 2>/dev/null)
  if [[ "$got" == "$pid $want "* ]]; then
    xcrun simctl io "$SIM" screenshot "$OUT" >/dev/null 2>&1
    [ -z "${FULL:-}" ] && sips -Z 600 "$OUT" >/dev/null; echo "ok $OUT"; exit 0   # FULL=1 で縮めない（ストアの写真用）
  fi
  echo "環境変数が届かなかった（$try 回目）: 起動 pid=$pid／アプリ「${got:-記録なし}」" >&2
done
echo "NG：3回とも環境変数が届かず（撮っていない）" >&2; exit 1
