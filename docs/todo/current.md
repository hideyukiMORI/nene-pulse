# いまのタスク — NeNe Pulse

> GitHub Issue が正。ここは要約であり、Markdown のチェックリストをタスク状態として扱わない。
> 更新は実測でだけ行う（「動くもの」は `make check` が通ったもの）。

## 段階

| 段階 | 状態 |
| --- | --- |
| Phase 0 言語の実測 | ✅ 2026-12-27（82 ケース・Bolt の 82 ケースと全件一致・ADR 0001） |
| Phase 1 文書とゲートの足場 | 🔄 Issue #1 |
| Phase 2 negative proof | 🔄 Issue #1 |
| Phase 3 縦切り（`/proc` の解析から） | 🔲 別 Issue |
| Phase 4 公開 | 🔲 別 Issue（Release の公開は施主の確認を取る） |

## 動くもの

- `make check`（道具の版・`swift build`・整形・lint・規約検査とその単体テスト・コミットの形）。target は 0 本で、製品コードは無い

## 動かないもの

- 製品そのもの（解析・差分・描画・端末・計測の読み取りは Phase 3）
- `swift test`（テスト target が無いので結線していない・ADR 0002）
- `main` への直接 push・force push が拒まれることは試していない（ruleset の読み戻しと PR の `BLOCKED` で代える・gate-proofs 第 4 節）

## 次の 1 手

Issue #1 を閉じたあと、Phase 3-1「`/proc` のテキストの解析（Core だけ・画面なし）」の Issue を立てる。
元のプログラムの解析のテストが見ていたこと（REQUIREMENTS 第 3 節の「解析」）を、整数の型で書き直したテストにしてから実装する。
