# NeNe Pulse — Agent Guide

Short English entry point. The authoritative handbook is [CLAUDE.md](CLAUDE.md) (Japanese);
the normative documents live in [docs/](docs/).

## Project identity

- Product: NeNe Pulse — a Swift terminal system monitor for WSL2 Ubuntu: CPU, memory, network and processes read from `/proc`, drawn as neon panels over digital rain
- Language / UI: Swift 6 / terminal (ANSI escapes, no ncurses)
- Package: `NeNePulse` (SwiftPM, Swift 6.4.1 pinned in `.swift-version`, zero external dependencies)
- Governing principle: **one meaning, one canonical implementation path, enforced by machines**

## Required reading before changing production code

1. `docs/ARCHITECTURE_CONSTITUTION.md`
2. `docs/PROJECT_LAYOUT.md`
3. `docs/CODING_RULES.md`
4. `docs/QUALITY_GATES.md`
5. `docs/DEVELOPMENT_WORKFLOW.md`
6. `docs/COMMIT_CONVENTIONS.md`
7. `docs/GLOSSARY.md`
8. `docs/REQUIREMENTS.md` (the owner's decisions)

Then the active issue, the relevant accepted ADRs, and any active waivers.

## Agent rules

- Do not invent a second implementation path because it is locally convenient.
- Do not weaken a gate to make a change pass. Fix the code instead.
- Do not mark a rule `active` in `docs/QUALITY_GATES.md` before its enforcement exists.
- Do not read the current time, randomness, locale, or environment outside the `nene-pulse` executable target (the composition root).
- Do not write a catch-all in a `switch`: `default:`, `@unknown default`, `case _:`, `case let x:`, `case (let x):`, `case .a, _:` or `case (_, _):`. They disable exhaustiveness checking.
- Do not write `init` in an `extension`; it can bypass a `private init` from another file of the same target.
- Do not use `async`, `await`, `Task`, `actor`, threads, Dispatch, or `@preconcurrency`.
- Do not add a SwiftPM target without `.treatAllWarnings(as: .error)` and `ExistentialAny`; the manifest beats command-line flags.
- Do not add external packages, and never a TUI or metrics library (owner's decision).
- Only `NeNePulseProbe` opens `/proc`; it keeps no state and never reads the clock. Only the composition root reads the clock; Core and Engine receive elapsed milliseconds as an argument.
- Do not carry the original prototype's code over as is. Rewrite it target by target to fit the rules; no baseline, no blanket suppression (ADR 0003).
- Carry numbers as integers (permille, bytes, milliseconds). There is no `String(format:)` without Foundation; Render builds decimal strings from integers in one place. `Double.squareRoot()` and friends call libm and do not link without importing it (ADR 0001, X-i and X-j).
- Check for counter wrap-around before subtracting and for zero before dividing; `UInt64` subtraction traps on underflow.
- Never write the title of the film the rain effect comes from, or its distributor's name, anywhere: product, README, code, comments or theme names (CNF-023). Say "digital rain". The English word for a mathematical grid of numbers has the same spelling and trips the check too; say "table" or "grid".
- Do not drop a decided requirement, add a feature listed under "not doing", or add sound without asking the owner first.
- Do not override the owner's decisions in `docs/REQUIREMENTS.md` or add features they did not ask for; ask first.
- Do not add suppressions, lint baselines, or tool exclusions without an active waiver (or at all, where the language forbids them).
- Do not claim a command passed unless it was actually executed.
- Prefer the smallest change that fully follows the canonical path.

## The only definition of done

```bash
make bootstrap   # once after clone
make check
```

Local and CI run exactly this. Use narrow checks while iterating; run the full gate before
moving the PR from Draft to Ready.

## Required completion report

Issue and rule IDs, files and behavior changed, verification commands and results,
documentation or schema changes, active waiver IDs (or `none`), remaining risks.

Investigation-only requests do not authorize editing, committing, pushing, or opening PRs.
