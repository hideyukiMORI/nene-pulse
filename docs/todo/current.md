# いまのタスク — NeNe Pulse

> GitHub Issue が正。ここは要約であり、Markdown のチェックリストをタスク状態として扱わない。
> 更新は実測でだけ行う（「動くもの」は `make check` が通ったもの）。

## 段階

| 段階 | 状態 |
| --- | --- |
| Phase 0 言語の実測 | ✅ 2026-12-27（82 ケース・Bolt の 82 ケースと全件一致・ADR 0001） |
| Phase 1 文書とゲートの足場 | ✅ 2026-12-27（Issue #1） |
| Phase 2 negative proof | ✅ 2026-12-27（Issue #1。GitHub 側 2 件を含む） |
| Phase 3-1 `/proc` の解析と履歴（Core） | 🔄 Issue #3 |
| Phase 3-2 差分と画面状態（Engine） | 🔲 別 Issue |
| Phase 3-3 描画・端末・`/proc` の読み取り・合成ルート | 🔲 別 Issue |
| Phase 4 公開 | 🔲 別 Issue（Release の公開は施主の確認を取る） |

## 動くもの

- `make check`（道具の版・`swift build`・整形・lint・規約検査とその単体テスト・`swift test`・コミットの形）
- Core: `/proc/stat`・`/proc/meminfo`・`/proc/net/dev`・`/proc/[pid]/stat`・`/proc/loadavg`・`/proc/uptime`・温度のファイルの解析、千分率の型、容量固定の履歴（テスト 32 件）

## 動かないもの

- 製品そのもの（差分・描画・端末・`/proc` の読み取りはまだ無い。実行ファイルは無い）
- `main` への直接 push・force push が拒まれることは試していない（ruleset の読み戻しと PR の `BLOCKED` で代える・gate-proofs 第 4 節）

## 次の 1 手

Phase 3-2: Engine に、2 回の計測の差から使用率と転送速度を出す計算（巻き戻り・経過 0・前回に無い対象は 0）、上位プロセス、履歴、
画面状態の遷移、キーから意図への変換を書く（REQUIREMENTS 第 3 節の「差分」「状態の遷移」「キー」）。
