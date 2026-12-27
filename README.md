# NeNe Pulse

A terminal system monitor in Swift for Ubuntu on WSL2 and Windows Terminal. CPU, memory, network and processes are read
straight from `/proc` and drawn as neon panels, with digital rain falling behind the history graph.
One binary, no external libraries, no ncurses.

Part of the NeNe series of small Swift terminal programs, alongside [NeNe Bolt](https://github.com/hideyukiMORI/nene-bolt),
[NeNe Swarm](https://github.com/hideyukiMORI/nene-swarm) and [NeNe Gambit](https://github.com/hideyukiMORI/nene-gambit).

🚧 **It runs, but there is no release yet.** Build it from source with Swift 6.4.1:

```bash
swift build -c release
.build/release/nene-pulse            # needs a terminal of at least 80 x 24
.build/release/nene-pulse --help
```

Six panels (system, CPU, memory, network, top processes, history), five 256-colour themes, 30 frames a second,
and only the cells that changed are written. Keys: `q` quit, space pause, `r` reset history, `+` `-` sampling interval,
`t` theme, `c` `m` sort by CPU or memory, `[` `]` rain density.

It has been checked in a pseudo-terminal only. Screenshots from Windows Terminal and a one-line installer come next.

## Development

```bash
make bootstrap   # once after cloning (commit hook and a static SwiftLint binary)
make check       # the one definition of done, identical locally and on CI
```

- Swift 6.4.1 (`.swift-version`), SwiftPM only, zero external dependencies in the product
- Entry points: [CLAUDE.md](CLAUDE.md) (Japanese) and [AGENTS.md](AGENTS.md) (English). What the machines enforce right now is in [docs/QUALITY_GATES.md](docs/QUALITY_GATES.md); the owner's decisions are in [docs/REQUIREMENTS.md](docs/REQUIREMENTS.md)

## License

MIT ([LICENSE](LICENSE))
