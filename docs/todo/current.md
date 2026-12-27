# いまのタスク — NeNe Pulse

> GitHub Issue が正。ここは要約であり、Markdown のチェックリストをタスク状態として扱わない。
> 更新は実測でだけ行う（「動くもの」は `make check` が通ったもの）。

## 段階

| 段階 | 状態 |
| --- | --- |
| Phase 0 言語の実測 | ✅ 2026-12-27（82 ケース・Bolt の 82 ケースと全件一致・ADR 0001） |
| Phase 1 文書とゲートの足場 | ✅ 2026-12-27（Issue #1） |
| Phase 2 negative proof | ✅ 2026-12-27（Issue #1。GitHub 側 2 件を含む） |
| Phase 3-1 `/proc` の解析と履歴（Core） | ✅ 2026-12-27（Issue #3） |
| Phase 3-2 差分・画面状態・キー・雨（Engine） | ✅ 2026-12-27（Issue #5） |
| Phase 3-3 描画・端末・`/proc` の読み取り・実行ファイル | 🔄 Issue #7 |
| Phase 3-3 描画・端末・`/proc` の読み取り・合成ルート | 🔲 別 Issue |
| Phase 4 公開 | 🔲 別 Issue（Release の公開は施主の確認を取る） |

## 動くもの

- `make check`（道具の版・`swift build`・整形・lint・規約検査とその単体テスト・`swift test`・コミットの形）
- Core: `/proc/stat`・`/proc/meminfo`・`/proc/net/dev`・`/proc/[pid]/stat`・`/proc/loadavg`・`/proc/uptime`・温度のファイルの解析、千分率の型、容量固定の履歴、1 回の収集をまとめて値にする `SystemReading.parse`（テスト 37 件）
- Engine: 2 回の計測の差からの使用率と転送速度（巻き戻り・経過 0・前回に無い対象は 0）、上位プロセス、履歴、画面状態の遷移、収集間隔、キーの読み取りと割り当て、デジタルレイン（テスト 40 件）
- Render: 格子・配色 5 種・画面の分割・6 つのパネル・起動画面・小さい端末の文言（テスト 26 件）
- Terminal: 端末の出入り・シグナル・差分出力（テスト 7 件）／Probe: `/proc` の読み取り（テスト 5 件）
- `nene-pulse`: 1 本のループで 1 秒に 30 フレーム。`--skip-boot`・`--theme`・`--frames`・`--seed`・`--help`・`--version`。疑似端末の smoke 40 項目

## 動かないもの

- 配布（install.sh・Release）。いまは `swift build -c release` で作る
- Windows Terminal の実機での確認（罫線・1/8 ブロックの見え方）。疑似端末の smoke は代わりにならない（QLT-013）
- `main` への直接 push・force push が拒まれることは試していない（ruleset の読み戻しと PR の `BLOCKED` で代える・gate-proofs 第 4 節）

## 次の 1 手

Phase 4: 施主が Windows Terminal で動かして見え方を確かめる → README に実機の画面写真 → 配布（package-release・install.sh）。
Release の公開は施主の確認を取る。
