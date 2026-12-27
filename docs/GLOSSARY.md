# 用語集 — NeNe Pulse

> Status: normative（規範）/ 2026-12-27 初版
> ここに載っている語は、コード・ドキュメント・Issue で**同じ意味**で使う。同義語を発明しない。

| 語 | 意味 | 型／場所 |
| --- | --- | --- |
| 結果（outcome） | 期待される成功・失敗を表す閉じた型 | `*Outcome` |
| 拒否理由（rejection / failure） | 結果に添える閉じた理由の集合 | `*Rejection` / `*Failure` |
| 合成ルート | 依存を結ぶ唯一の場所。時計・乱数・環境を読み、標準入出力と終了コードを持つ | `nene-pulse`（executable target） |
| 描画（render） | スナップショット・履歴・表示の状態から文字セルの格子という値を作ること。端末への書き出しは含まない | `NeNePulseRender` |
| 隔離区画 | 可変性を許した唯一の場所 | ARC-005 の表 |
| 規約検査（conformance） | NeNe Pulse 固有の自作ゲート | `eng/conformance.py`（CNF-NNN） |
| waiver | 1 つの規則に対する期限付きの狭い例外 | `docs/waivers/WVR-NNNN-*.md` |
| 機械強制の状態 | active / planned / 不能 / 不採用 | `docs/QUALITY_GATES.md` の強制マトリクス |
| negative proof | ゲートが意図した規則で落ちることの実測 | `docs/quality/gate-proofs.md` |
| 計測値（reading） | ある瞬間に `/proc` から読んだ値。累積カウンタ（起動してからの合計）と、その時点の量（メモリ・負荷）がある | `NeNePulseCore` |
| 累積カウンタ（counter） | 増え続ける数（CPU の clock tick・ネットワークのバイト数・プロセスの CPU 時間）。使用率と転送速度は 2 回の差から出す | `NeNePulseCore` |
| 収集（sample） | Probe で計測値を読み、Engine で前回との差を取り、スナップショットを作る 1 回のこと。収集間隔ごとに行う | 合成ルート |
| スナップショット（snapshot） | 1 回の収集の結果。画面に出す値がすべて入っている。Render はこれを読むだけ | `NeNePulseEngine` |
| 千分率（permille） | 使用率の持ち方。0〜1000 の整数。小数点 1 桁の % に直すのは Render だけ | `NeNePulseCore` |
| 収集間隔（sample interval） | 収集と収集の間の長さ。0.25 / 0.5 / 1 / 2 / 3 / 5 秒の 6 段（FR-09） | `NeNePulseEngine` |
| 履歴（history） | CPU・メモリ・ネットワークの直近 240 件。古いものから上書きする（FR-05） | 入れ物は `NeNePulseCore` |
| 画面の状態（app state） | 起動画面・初期化・計測中・一時停止・終了。閉じた enum（FR-08） | `NeNePulseEngine` |
| キー（key） | 端末から届いたバイト列を 1 つずつに分けたもの。文字・Ctrl+C・Esc・その他（読み飛ばすエスケープ列） | `NeNePulseTerminal` |
| 意図（command） | キーが表す操作。終了・一時停止・履歴を消す・速く・遅く・テーマ・並び順・雨の濃さ | `NeNePulseEngine` |
| パネル（panel） | 罫線で囲んだ画面の区画。SYSTEM / CPU / MEMORY / NETWORK / TOP PROCESS / HISTORY の 6 つ（FR-01） | `NeNePulseRender` |
| 画面の分割（layout） | 端末の大きさからパネルの位置と大きさを決めること | `NeNePulseRender` |
| テーマ（theme） | 色の組。5 種類（FR-06）。色の値の唯一の持ち主 | `NeNePulseRender` |
| デジタルレイン（digital rain） | 文字が上から降ってきて残像を残す演出。起動画面と HISTORY パネルの背景に出す（FR-07）。映画の題名では呼ばない（FR-14） | 進め方は `NeNePulseEngine` |
| セル格子（cell grid） | 1 フレーム分の文字セルの 2 次元配列。Render が作り、Terminal が差分で書く | `NeNePulseRender` |
| フレーム（frame） | 画面を 1 回描く単位。1 秒に 30 回（FR-10）。何ミリ秒で 1 フレームかは合成ルートだけが決める | 合成ルート |

## 使ってはいけない語

`Manager` / `Helper` / `Util` / `Utils` / `Common` を型名の語尾に使わない（SWF-010）。
役割を語る名前が思いつかないときは、その型が 2 つの責務を持っている可能性が高い。
