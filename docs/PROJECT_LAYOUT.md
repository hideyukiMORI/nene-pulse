# モジュール構成と依存規則 — NeNe Pulse

> Status: normative（規範）/ 2026-12-27 初版
> パッケージ: SwiftPM `NeNePulse`（`Package.swift`）

モジュールグラフはアーキテクチャの一部である。**ディレクトリの命名規約だけでは依存の境界にならない。**
承認された一覧の機械可読な正本は `docs/architecture/module-graph.txt` で、規約検査が `Package.swift` の宣言と突き合わせる（ARC-002・CNF-010）。

---

## 1. 承認されたモジュール

空の「将来用 target」を作らない。下の一覧は「承認された形」である（ADR 0004）。
**2026-12-27 時点で `Package.swift` にあるのは `NeNePulseCore`・`NeNePulseEngine` とそのテスト（Issue #3・#5）だけ**。残りの target は最初の具体的な責務が生じた PR で足す。

```text
nene-pulse (executable)
    合成ルート。時計・乱数のシード・起動オプションを読み、5 つの target を組み立ててフレームを回す。
    画面の状態・前回の計測値・履歴・表示の選択を持つ。標準入出力への直書きと終了コードを持つ唯一の場所（ARC-006 / ARC-007）

NeNePulseProbe
    `/proc` のファイルとホスト名・カーネル名・コア数を読み、Core の解析に渡して値にする。状態を持たない。時計を知らない。unsafe 系 API を許す区画（SWF-009）

NeNePulseTerminal
    セル格子 → ANSI の差分出力・termios・シグナル・キー入力のバイト列・端末の大きさ。unsafe 系 API を許す区画（SWF-009）

NeNePulseRender
    スナップショット＋履歴＋表示の状態 → 文字セルの格子（テーマ・画面の分割・6 つのパネル・起動画面・数値の表示用の文字列）。端末を知らない。出力は値

NeNePulseEngine
    2 回の計測の差から使用率と転送速度を出す・上位プロセスの並べ方・履歴に足す・画面の状態の遷移・収集間隔・キーと意図の対応・デジタルレインの 1 ステップ。
    Core の値を受け取って値を返す。乱数は引数で受け取る。時計を知らない（経過ミリ秒は引数）

NeNePulseCore
    `/proc` のテキストの解析・計測値の型（累積カウンタ・メモリ・負荷・稼働時間）・千分率やバイト数の型・容量固定の履歴の入れ物。
    時刻・乱数源・端末・ファイル・Foundation を知らない。値型＋純粋関数
```

テスト target は `<target>Tests`（`NeNePulseCoreTests` 等）で、Swift Testing だけを import できる（SWF-016）。

---

## 2. 許可された依存グラフ

```text
NeNePulseCore      -> （無し）
NeNePulseEngine    -> NeNePulseCore
NeNePulseRender    -> NeNePulseCore, NeNePulseEngine
NeNePulseTerminal  -> NeNePulseRender                         ＋ 標準モジュール Glibc
NeNePulseProbe     -> NeNePulseCore                           ＋ 標準モジュール Glibc
nene-pulse         -> 上の 5 つすべて（明示的な合成のためだけに） ＋ 標準モジュール Glibc
```

ここに無い依存はすべて禁止である。とくに:

- Core / Engine / Render -> Foundation・FoundationEssentials・Glibc・Dispatch: **禁止**（標準モジュールはビルドグラフでは塞げないので CNF-011 が塞ぐ）
- 宣言していない推移的な依存の import（例: Terminal -> Core）: **禁止**（SwiftPM は拒まない・M6-e。CNF-011 が塞ぐ）
- Core -> Engine、Engine -> Render 等の逆向き: 禁止（SwiftPM が `no such module` で拒み、CNF-010 が宣言を拒む）
- Terminal -> Core / Engine / Probe: 禁止（Terminal はセル格子しか知らない）
- Probe -> Engine / Render / Terminal: 禁止（Probe は読んで値にするだけ）
- 何か -> 合成ルート: 禁止
- Foundation: どの target からも禁止（SWF-014）

---

## 3. 各モジュールの責務

### `NeNePulseCore`

意味の正本を持つ。`/proc/stat`・`/proc/meminfo`・`/proc/net/dev`・`/proc/[pid]/stat`・`/proc/loadavg`・`/proc/uptime` のテキストを値にする解析は、ここに 1 経路ずつ。
読めない行は閉じた enum の失敗で返す。数値は整数（千分率・バイト・ミリ秒・clock tick）で持つ。容量固定の履歴の入れ物もここに置く。

### `NeNePulseEngine`

時計を知らない計算。前回と今回の累積カウンタと経過ミリ秒から、使用率（千分率）と転送速度（バイト毎秒）を出す。カウンタの巻き戻りと経過 0 は 0 にする。
ネットワークの合計に入れるインターフェースの判定（FR-03）・上位プロセスの並べ方・履歴に 1 件足す経路・画面の状態の遷移・収集間隔の段・キーと意図の対応・
デジタルレインの 1 ステップもここ。乱数は `inout` で受け取った乱数源からだけ引く（CNF-012 は `using:` の無い `random(...)` を拒む）。

### `NeNePulseRender`

スナップショット・履歴・表示の状態から文字セルの 2 次元配列を作る。色は Render のテーマだけが持つ。画面の分割（80 × 24 から。32 行以上で HISTORY）・
6 つのパネル・起動画面・「TERMINAL TOO SMALL」・単位つきの数値と棒グラフの文字列もここで値として作る。1 セルには表示幅 1 の文字だけを置く（FR-12）。

### `NeNePulseTerminal`

alternate screen・カーソル非表示・自動改行を切る・256 色・前フレームとの差分・1 フレーム 1 回の `write`・SIGWINCH・
**異常終了でも端末を必ず復元**。キー入力のバイト列を閉じた enum のキーに変える。可変性の隔離区画（ARC-005）。

### `NeNePulseProbe`

`/proc` のファイルを EOF まで読む（大きさが 0 と報告されるため）・`/proc` の数字のディレクトリを数える・ホスト名・カーネル名・コア数・clock tick・ページの大きさ・温度のファイル。
読んだテキストを Core の解析に渡し、Core の型で返す。読めなかったことは閉じた enum の失敗で返す。**状態を持たず、時計を読まない。**

### `nene-pulse`

依存を結ぶ。「何ミリ秒で 1 フレームか」「いつ収集するか」はここが決める。前回の計測値・履歴・画面の状態・表示の選択・雨の状態・乱数の状態の持ち主（ARC-004）。
端末出力（起動できなかった理由・`--help`・`--version`・`--frames` の計測の 1 行）と終了コードを扱ってよい唯一の場所（ARC-006）。

---

## 4. ソースの置き場

| 種類 | 置き場 |
| --- | --- |
| production | `Sources/<target>/`（`path:` で変えない・CNF-009） |
| テスト | `Tests/<target>Tests/`（規約検査の対象。決定性・網羅性の禁止も適用する） |
| 検査設定 | `.swiftlint.yml`・`.swift-format`（直下の 2 つだけ・CNF-007） |
| 規約検査とその単体テスト | `eng/conformance.py`・`eng/tests/` |
| 依存グラフの正本 | `docs/architecture/module-graph.txt` |
| 生成コード | 無い（SwiftPM のビルドプラグインを使わない・SWF-009） |
| 道具の置き場 | `.tools/`（git 管理外。`eng/install-tools.sh` が lock の SHA-256 で入れる） |
