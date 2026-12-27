# NeNe Pulse

A terminal system monitor in Swift for Ubuntu on WSL2 and Windows Terminal. CPU, memory, network and processes are read
straight from `/proc` and drawn as neon panels, with digital rain falling behind the history graph.
One binary, no external libraries, no ncurses.

Part of the NeNe series of small Swift terminal programs, alongside [NeNe Bolt](https://github.com/hideyukiMORI/nene-bolt),
[NeNe Swarm](https://github.com/hideyukiMORI/nene-swarm) and [NeNe Gambit](https://github.com/hideyukiMORI/nene-gambit).

🚧 **Nothing runs yet.** A working prototype exists outside this repository; it is being rewritten target by target to fit the rules.
So far the `/proc` parsers, the rate calculations (CPU usage, transfer speed, top processes), the screen states, the key bindings
and the digital rain are in, with their tests. The screen and the executable come next.

## Development

```bash
make bootstrap   # once after cloning (commit hook and a static SwiftLint binary)
make check       # the one definition of done, identical locally and on CI
```

- Swift 6.4.1 (`.swift-version`), SwiftPM only, zero external dependencies in the product
- Entry points: [CLAUDE.md](CLAUDE.md) (Japanese) and [AGENTS.md](AGENTS.md) (English). What the machines enforce right now is in [docs/QUALITY_GATES.md](docs/QUALITY_GATES.md); the owner's decisions are in [docs/REQUIREMENTS.md](docs/REQUIREMENTS.md)

## License

MIT ([LICENSE](LICENSE))
