# NeNe Pulse

Ubuntu（WSL2）と Windows Terminal のための、Swift で書いた端末のシステムモニタです。CPU・メモリ・ネットワーク・プロセスを `/proc` から直接読み、
ネオンのパネルに描きます。履歴のグラフの後ろにはデジタルレインが降ります。実行ファイルは 1 つで、外部のライブラリも ncurses も使いません。

Swift の小さな端末プログラムの NeNe シリーズの 1 つです。兄弟に [NeNe Bolt](https://github.com/hideyukiMORI/nene-bolt)、
[NeNe Swarm](https://github.com/hideyukiMORI/nene-swarm)、[NeNe Gambit](https://github.com/hideyukiMORI/nene-gambit) があります。

![Windows Terminal で動く NeNe Pulse（Neon Green のテーマ）](docs/images/neon-green.png)

[![release](https://img.shields.io/github/v/release/hideyukiMORI/nene-pulse)](https://github.com/hideyukiMORI/nene-pulse/releases/latest)
![platform](https://img.shields.io/badge/platform-Linux%20x86__64%20%2F%20WSL2-555)
![license](https://img.shields.io/badge/license-MIT-555)

[English](README.md) · **日本語**

🧪 **ベータ版です。** [v0.1.0](https://github.com/hideyukiMORI/nene-pulse/releases/tag/v0.1.0) をベータとして公開しています。画面写真は Windows Terminal で撮ったものです。

---

## 入れ方

次の 1 行で入ります。

```bash
curl -fsSL https://raw.githubusercontent.com/hideyukiMORI/nene-pulse/main/install.sh | bash
```

最新の Release を落とし、`SHA256SUMS` で照合してから `~/.local/bin/nene-pulse` に入れます。照合に失敗したら何も入れません。
スクリプトは [install.sh](install.sh) の 45 行ほどです。

- 動作環境: Linux（x86_64）・glibc 2.35 以上（Ubuntu 22.04 以降）。WSL2 の Ubuntu と Windows Terminal 向けに作っています
- Swift は要りません。Swift の標準ライブラリを静的にリンクした 1 つのファイルで、動的に依存するのは libc・libm・libstdc++・libgcc_s だけです
- 消すとき: `rm ~/.local/bin/nene-pulse`。ほかのファイルは書きません

**PowerShell から**（Windows・WSL あり）:

```powershell
irm https://raw.githubusercontent.com/hideyukiMORI/nene-pulse/main/install.ps1 | iex
```

既定の WSL の中で同じインストーラを動かし、`%LOCALAPPDATA%\nene-pulse\bin` に小さな `nene-pulse.cmd` を置いて、そのフォルダをユーザーの PATH に足します。
別の WSL を使うときは `NENE_PULSE_DISTRO` を指定してください。

clone して動かすなら `swift build -c release && .build/release/nene-pulse` です（Swift 6.4.1）。

## 使い方

```bash
nene-pulse            # 端末は 80 × 24 以上が必要です
nene-pulse --help
```

パネルは 6 つ（システム・CPU・メモリ・ネットワーク・上位のプロセス・履歴）、256 色のテーマは 5 種類です。1 秒に 30 フレームで描き、
変わったセルだけを書き出します。

| キー | |
| --- | --- |
| `q` | 終わります（Ctrl+C でも終わります。どの終わり方でも端末は元に戻ります） |
| スペース | 一時停止と再開 |
| `r` | 履歴を消します |
| `+` `-` | 収集の間隔 |
| `t` | 次のテーマ（Neon Green・Cyberpunk・Amber CRT・Ice Blue・Digital Rain） |
| `c` `m` | プロセスを CPU 順・メモリ順に並べます |
| `[` `]` | 雨の量 |

![Cyberpunk のテーマ](docs/images/cyberpunk.png)

![Amber CRT のテーマ](docs/images/amber-crt.png)

![Ice Blue のテーマ](docs/images/ice-blue.png)

| 起動オプション | |
| --- | --- |
| `--skip-boot` | 起動画面を出さずに始めます |
| `--theme N` | テーマを 0〜4 で選びます（上の並び順） |
| `--frames N` | N フレーム描いて、かかった時間を標準エラーに出して終わります |
| `--seed N` | デジタルレインの種 |
| `--version` | 版を出して終わります |

## 開発

```bash
make bootstrap           # clone の直後に 1 回（コミットフックと SwiftLint の静的バイナリ）
make check               # 唯一の完了定義（ローカルと CI で同じ）
make release TAG=v<版>   # 配布物を作ります（検査を通ったときだけ）
```

- Swift 6.4.1（`.swift-version`）・SwiftPM だけ・製品の外部依存は 0
- 入口は [CLAUDE.md](CLAUDE.md)（日本語）と [AGENTS.md](AGENTS.md)（英語）です。いま機械が守らせている決まりは [docs/QUALITY_GATES.md](docs/QUALITY_GATES.md)、施主の決定は [docs/REQUIREMENTS.md](docs/REQUIREMENTS.md) にあります

## ライセンス

MIT（[LICENSE](LICENSE)）
