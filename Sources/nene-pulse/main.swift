// 合成ルート（ARC-006）。時計・乱数・起動オプションを読み（ARC-007）、Core・Engine・Render・Terminal・Probe を組み立てて
// 1 本のループを回す。端末の外へ出すのは `--help` と `--version`、起動できなかった理由 1 行、`--frames` の結果 1 行、終了コードだけ。

import Glibc
import NeNePulseTerminal

let arguments = Array(CommandLine.arguments.dropFirst())
if arguments == ["--version"] {
    print("nene-pulse \(Version.current)")
    exit(0)
}
if arguments == ["--help"] {
    print(LaunchOptions.usage)
    exit(0)
}

let options: LaunchOptions
switch LaunchOptions.parse(arguments) {
case .parsed(let parsed):
    options = parsed
case .rejected(let reason):
    Console.report("nene-pulse: \(reason)")
    exit(2)
}

switch Console.open() {
case .opened:
    break
case .notATerminal:
    Console.report("nene-pulse: 端末の中で起動してください（標準入力と標準出力が端末でない）")
    exit(1)
case .failed:
    Console.report("nene-pulse: 端末の設定を読み書きできない")
    exit(1)
}

var systemRandom = SystemRandomNumberGenerator()
var session = Session(options: options, seed: options.seed ?? systemRandom.next())
session.run()
Console.close()
if options.frames != nil {
    Console.report(session.summary)
}
exit(0)
