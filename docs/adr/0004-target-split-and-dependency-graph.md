# ADR 0004 — target は Core・Engine・Render・Terminal・Probe・合成ルートの 6 つに分け、`/proc` を読む区画を Probe ただ 1 つにする

- 状態: 受理
- 日付: 2026-12-27
- Issue: #1
- 影響する規則: ARC-002 / ARC-003 / ARC-006 / ARC-007 / ARC-011 / CNF-010 / CNF-011 / CNF-012 / CNF-014

## 文脈

依存方向を物理的にする（ARC-002）には、責務ごとに SwiftPM の target を分け、禁じた向きを「import できない」状態にする必要がある。
兄弟の NeNe Gambit・Reversi・Igo・Poker・Swarm・Bolt は、Core・Engine・Render・Terminal・合成ルートの 5 つの target で作っている（各リポジトリの ADR 0004）。
Phase 0 の実測で、SwiftPM は兄弟の target の import を拒むが、**推移的な依存の import は拒まない**ことを確かめた（M6-a・M6-e・M6-f）。

NeNe Pulse が兄弟と違うのは、**外の状態（`/proc` とホスト名）を読むのが仕事**であること。兄弟のゲームは外から何も読まないので、Glibc に触れるのは Terminal と合成ルートだけで足りた。
元のプログラムは、収集の型（`*Collector`）が `/proc` を開き、解析し、前回の値を覚え、時計も読んでいた。1 つの型に 4 つの責務があり、解析のテストだけが切り出されていた。

## 決定

依存グラフの正本は `docs/architecture/module-graph.txt` とし、次の 6 つの target とそれぞれのテスト target を承認する。

```text
NeNePulseCore      `/proc` のテキストの解析・計測値の型（累積カウンタ・メモリ・負荷）・千分率やバイト数の型・容量固定の履歴の入れ物（依存なし）
NeNePulseEngine    2 回の計測の差から使用率と転送速度を出す・上位プロセスの並べ方・履歴に足す・画面の状態の遷移・収集間隔・キーと意図の対応・デジタルレインの 1 ステップ（-> Core）
NeNePulseRender    スナップショット＋履歴＋表示の状態 → 文字セルの格子（テーマ・画面の分割・パネル・数値の表示用の文字列）（-> Core, Engine）
NeNePulseTerminal  セル格子 → ANSI の差分出力・termios・シグナル・キー入力のバイト列・端末の大きさ（-> Render ＋ Glibc・unsafe を許す）
NeNePulseProbe     `/proc` のファイルとホスト名・カーネル名・コア数を読み、Core の解析に渡して値にする（-> Core ＋ Glibc・unsafe を許す）
nene-pulse         合成ルート。時計・乱数のシード・起動オプションを読む唯一の場所。フレームを回す（-> 上の 5 つ ＋ Glibc）
```

- **`/proc` を開くのは Probe だけ**。Probe は状態を持たず、「いまの累積カウンタ」を Core の型で返す。前回の値を覚えるのは合成ルートで、差を取るのは Engine の関数（経過ミリ秒は引数）
- **時計を読むのは合成ルートだけ**（ARC-007）。Probe も Terminal も時刻を知らない。Terminal がキーを待つ長さは合成ルートが引数で渡す
- 数値は整数で運ぶ（千分率・バイト・ミリ秒）。Core と Engine と Render は標準モジュールを import しないので、`Double` の整形（`String(format:)`）は使えない。小数点つきの表示は Render が整数から組み立てる
- 雨の乱数は合成ルートが持つシード付きの PRNG で、Engine に `inout` で渡す
- unsafe 系 API を許す区画は Terminal と Probe の 2 つ（`ioctl`・`termios`・`readdir`・`uname` に要る）
- target は最初の具体的な責務が生じた PR で `Package.swift` に足す。Phase 1 の `Package.swift` の target は 0 本

## 強制

- **active** → SwiftPM の target グラフ＋CNF-010（`Package.swift` と正本の一致）＋CNF-011（import の許可リスト）＋CNF-012（合成ルート以外で時計・乱数源・`CommandLine`・環境を読まない）＋CNF-014（unsafe 系は `unsafe=allowed` の target だけ）
- **不能**: 「Probe 以外が `/proc` を開かない」ことそのものは字句では見ていない。ファイルを開くには Glibc が要り、Glibc を import できるのは Terminal・Probe・合成ルートだけ（CNF-011）なので、Core・Engine・Render には書けない。Terminal と合成ルートが開かないことはレビュー事項

## 結果

- 解析（Core）と差分（Engine）は、ファイルも時計も無しでテストできる。見本のテキストと経過ミリ秒を渡すだけでよい
- 「Core は時計も端末もファイルも知らない」が、import の失敗で守られる
- 失うもの: 合成ルートが「前回の計測値」を持って Engine に渡す分、元のプログラムより呼び出しが 1 段増える

## 却下した選択肢

| 選択肢 | 却下の理由 |
| --- | --- |
| 1 つの target にまとめ、ディレクトリで分ける（元のプログラムの形） | ディレクトリの命名だけでは依存の境界にならない |
| `/proc` を読むのを Terminal に置く | Terminal は端末しか知らない（ARC-011）。計測の読み取りが端末の区画に混ざると、名前が責務を表さなくなる |
| `/proc` を読むのを合成ルートに置く | プロセスの一覧（`readdir`）とカーネル名（`uname`）は unsafe 系 API が要る。合成ルートに unsafe を許すと、いちばん大きな区画が検査の外に出る |
| 兄弟と同じ 5 つのままにし、Engine を無くす | 差分・並べ方・状態の遷移・雨は「時計を知らない純粋な計算」で、解析（Core）とも描画（Render）とも違う責務。5 つの形を保つために混ぜない |
| Core が Foundation を import し、`String(format:)` と `Double` で整形する | Foundation は `Date`・`ProcessInfo`・`FileManager` を連れてくる（M5-a・M5-j）。決定性の禁止が字句の検査だけに頼ることになる |
