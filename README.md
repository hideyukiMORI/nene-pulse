# NeNe Pulse

A terminal system monitor in Swift for Ubuntu on WSL2 and Windows Terminal. CPU, memory, network and processes are read
straight from `/proc` and drawn as neon panels, with digital rain falling behind the history graph.
One binary, no external libraries, no ncurses.

Part of the NeNe series of small Swift terminal programs, alongside [NeNe Bolt](https://github.com/hideyukiMORI/nene-bolt),
[NeNe Swarm](https://github.com/hideyukiMORI/nene-swarm) and [NeNe Gambit](https://github.com/hideyukiMORI/nene-gambit).

![NeNe Pulse in Windows Terminal, the Neon Green theme](docs/images/neon-green.png)

[![release](https://img.shields.io/github/v/release/hideyukiMORI/nene-pulse)](https://github.com/hideyukiMORI/nene-pulse/releases/latest)
![platform](https://img.shields.io/badge/platform-Linux%20x86__64%20%2F%20WSL2-555)
![license](https://img.shields.io/badge/license-MIT-555)

**English** · [日本語](README.ja.md)

🧪 **Beta.** [v0.1.0](https://github.com/hideyukiMORI/nene-pulse/releases/tag/v0.1.0) is out as a beta. The screenshots are from Windows Terminal.

---

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/hideyukiMORI/nene-pulse/main/install.sh | bash
```

This downloads the latest release, verifies it against `SHA256SUMS`, and only then installs it as `~/.local/bin/nene-pulse`.
If the checksum doesn't match, nothing is installed. The whole script is [install.sh](install.sh), about 45 lines.

- Requirements: Linux on x86_64 with glibc 2.35 or newer (Ubuntu 22.04+). Made for Ubuntu under WSL2 with Windows Terminal
- No Swift needed. It is a single file with the Swift standard library linked statically; the only dynamic dependencies are libc, libm, libstdc++ and libgcc_s
- To uninstall: `rm ~/.local/bin/nene-pulse`. It writes nothing else to disk

**From PowerShell** (Windows, with WSL):

```powershell
irm https://raw.githubusercontent.com/hideyukiMORI/nene-pulse/main/install.ps1 | iex
```

It runs the same installer inside your default WSL distribution, then puts a small `nene-pulse.cmd` in `%LOCALAPPDATA%\nene-pulse\bin` and adds that folder to your user PATH.
Set `NENE_PULSE_DISTRO` to use another distribution.

From a clone instead: `swift build -c release && .build/release/nene-pulse` (Swift 6.4.1).

## How to use it

```bash
nene-pulse            # needs a terminal of at least 80 x 24
nene-pulse --help
```

Six panels (system, CPU, memory, network, top processes, history), five 256-colour themes, 30 frames a second,
and only the cells that changed are written.

| Key | |
| --- | --- |
| `q` | Quit (Ctrl+C works too; however it ends, your terminal is restored) |
| Space | Pause and resume |
| `r` | Reset the history |
| `+` `-` | Sampling interval |
| `t` | Next colour theme (Neon Green, Cyberpunk, Amber CRT, Ice Blue, Digital Rain) |
| `c` `m` | Sort the processes by CPU or by memory |
| `[` `]` | Rain density |

![The Cyberpunk theme](docs/images/cyberpunk.png)

![The Amber CRT theme](docs/images/amber-crt.png)

![The Ice Blue theme](docs/images/ice-blue.png)

| Option | |
| --- | --- |
| `--skip-boot` | Start without the boot screen |
| `--theme N` | Start in theme 0 to 4, in the order above |
| `--frames N` | Draw N frames, print the timing to stderr, and exit |
| `--seed N` | Seed of the digital rain |
| `--version` | Print the version and exit |

## Development

```bash
make bootstrap           # once after cloning (commit hook and a static SwiftLint binary)
make check               # the one definition of done, identical locally and on CI
make release TAG=v<ver>  # build the release artifacts (only if they pass the checks)
```

- Swift 6.4.1 (`.swift-version`), SwiftPM only, zero external dependencies in the product
- Entry points: [CLAUDE.md](CLAUDE.md) (Japanese) and [AGENTS.md](AGENTS.md) (English). What the machines enforce right now is in [docs/QUALITY_GATES.md](docs/QUALITY_GATES.md); the owner's decisions are in [docs/REQUIREMENTS.md](docs/REQUIREMENTS.md)

## License

MIT ([LICENSE](LICENSE))
