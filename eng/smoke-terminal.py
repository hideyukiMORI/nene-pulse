#!/usr/bin/env python3
"""実行ファイルを疑似端末（pty）の中で動かし、描画・キー・終わり方ごとの端末の復元を確かめる（FR-08・FR-09・FR-11・FR-13・FR-15）。

    python3 eng/smoke-terminal.py <nene-pulse の実行ファイル>

見ること:
- alternate screen に入り、起動画面（`press any key to skip`）の後に 256 色でパネル（`SYSTEM`）を描く
- `t` で次のテーマ（Cyberpunk）に替わり、space で一時停止（`|| PAUSED`）になる
- 起動画面でキーを押すと、起動画面を飛ばしてパネルを描く
- `q`・Ctrl+C（バイト 0x03）・SIGTERM のどれで終わっても exit 0 で、出力の最後が端末を戻す列で、termios が起動前と同じ
- SIGSEGV（異常終了）でも端末を戻してから、そのシグナルで死ぬ
- 端末を小さくすると落ちずに `TERMINAL TOO SMALL` を出し、戻すと画面を描き直す
- `--skip-boot --frames 5` は 5 フレームで終わり、端末を戻した後に結果を 1 行出す
- `--version` と `--help` は端末に入らずに exit 0。間違った起動オプションは exit 2、端末の外から起動すると exit 1（どちらも理由を 1 行）

標準ライブラリだけで書く。Windows Terminal での見え方の代わりにはならない（QLT-013）。
移植元: NeNe Bolt eng/smoke-terminal.py（コミット 5c1bbd5 の時点の形。元は NeNe Swarm・NeNe Igo）。
毎フレーム出力が続くので、終わるまで読み続ける形のまま使う。端末は 80 × 24。
"""

from __future__ import annotations

import fcntl
import os
import pty
import re
import select
import signal
import struct
import subprocess
import sys
import termios
import time

ENTER, LEAVE, SHOW, PANEL = "\x1b[?1049h", "\x1b[?1049l", "\x1b[?25h", "SYSTEM"


def run(binary: str, keys: list[bytes], send: int | None = None, shrink: bool = False,
        arguments: tuple[str, ...] = ("--seed", "1"), settle: float = 2.0) -> tuple[str, int, bool]:
    master, slave = pty.openpty()
    fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 80, 0, 0))
    before = termios.tcgetattr(slave)
    pid = os.fork()
    if pid == 0:
        os.setsid()
        fcntl.ioctl(slave, termios.TIOCSCTTY, 0)
        for fd in (0, 1, 2):
            os.dup2(slave, fd)
        os.execv(binary, [binary, *arguments])
    chunks: list[bytes] = []

    def pump(seconds: float) -> None:
        end = time.time() + seconds
        while time.time() < end:
            ready, _, _ = select.select([master], [], [], 0.05)
            if ready:
                try:
                    chunks.append(os.read(master, 65536))
                except OSError:
                    return

    def pump_until(marker: bytes, after: int, seconds: float) -> int:
        # 決まった秒数ではなく文言が出るまで読む
        end = time.time() + seconds
        while time.time() < end:
            found = b"".join(chunks).find(marker, after)
            if found >= 0:
                return found
            pump(0.05)
        return -1

    # 起動画面（1.2 秒）が終わってパネルが出るまで待つ
    pump(settle)
    if shrink:
        # 大きさを変えると、端末は前面のプロセスに SIGWINCH を送る
        start = len(b"".join(chunks))
        fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 10, 40, 0, 0))
        small = pump_until(b"TERMINAL TOO SMALL", start, 5)
        fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 80, 0, 0))
        pump_until(PANEL.encode(), max(small, start), 5)
    for key in keys:
        os.write(master, key)
        # キーを読んで描き直すまで待つ。短いと次のキーと一緒に読まれ、描き直す前に終わる
        pump(0.7)
    if send is not None:
        os.kill(pid, send)
        pump(0.5)
    # 終わるまで読み続ける。読まずに待つと、毎フレーム描く出力で端末のバッファが埋まり、
    # 書き込みで止まった実行ファイルがキーを読めず、両方が待ち合って終わらない。10 秒で終わらなければ止めて失敗にする
    deadline = time.time() + 10
    while True:
        done, status = os.waitpid(pid, os.WNOHANG)
        if done:
            break
        if time.time() > deadline:
            os.kill(pid, signal.SIGKILL)
            _, status = os.waitpid(pid, 0)
            break
        pump(0.05)
    pump(0.2)
    after = termios.tcgetattr(slave)
    restored = after[0] == before[0] and after[3] == before[3]
    os.close(master)
    os.close(slave)
    return b"".join(chunks).decode("utf-8", "replace"), status, restored


def screen(text: str, rows: int = 24, columns: int = 80) -> list[str]:
    """出力を小さな端末として再生した、最後の画面の行（差分で書くので、出力の文字列そのものには画面の文言が続いて現れない）。"""
    grid = [[" "] * columns for _ in range(rows)]
    row = column = 0
    for match in re.finditer(r"\x1b\[([0-9;?]*)([A-Za-z])|(.)", text, re.S):
        params, final, char = match.groups()
        if char is not None:
            if char not in "\r\n" and 0 <= row < rows and 0 <= column < columns:
                grid[row][column] = char
            column += char not in "\r\n"
        elif final == "H":
            parts = (params or "1;1").split(";")
            row, column = int(parts[0]) - 1, int(parts[1]) - 1
        elif final == "J" and params == "2":
            grid = [[" "] * columns for _ in range(rows)]
    return ["".join(line) for line in grid]


def check(name: str, ok: bool, failures: list[str]) -> None:
    print(f"smoke: {'ok ' if ok else 'NG '} {name}")
    if not ok:
        failures.append(name)


def main() -> int:
    binary = sys.argv[1]
    failures: list[str] = []
    for label, keys, send, expect in (
        ("q", [b"t", b" ", b"q"], None, ("exit", 0)),
        ("Ctrl+C", [b"\x03"], None, ("exit", 0)),
        ("SIGTERM", [], signal.SIGTERM, ("exit", 0)),
        ("SIGSEGV", [], signal.SIGSEGV, ("signal", signal.SIGSEGV)),
        ("resize", [b"q"], None, ("exit", 0)),
        ("arrow", [b"\x1b[A", b"q"], None, ("exit", 0)),
    ):
        text, status, restored = run(binary, keys, send, shrink=label == "resize")
        actual = ("exit", os.WEXITSTATUS(status)) if os.WIFEXITED(status) else ("signal", os.WTERMSIG(status))
        check(f"{label}: 終わり方 {actual}", actual == expect, failures)
        check(f"{label}: alternate screen に入ってパネルを 256 色で描く",
              ENTER in text and PANEL in text and "38;5;" in text, failures)
        check(f"{label}: 最後に端末を戻す（カーソルを出し alternate screen を抜ける）",
              SHOW in text and text.rstrip().endswith(LEAVE), failures)
        check(f"{label}: termios の iflag と lflag が起動前と同じ", restored, failures)
        plain = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", text)  # 色とカーソルの CSI 列を除いた、書いた文字だけ
        last = "\n".join(screen(text[: text.rfind(LEAVE)]))
        if label == "q":
            check("起動画面を出してからパネルへ進む", plain.find("press any key to skip") < plain.find(PANEL), failures)
            check("t: 次のテーマ（Cyberpunk）に替わる", "t:Cyberpunk" in last, failures)
            check("space: 一時停止になる", "|| PAUSED" in last and "spc:resume" in last, failures)
            check("6 つのパネルのうち 80 × 24 に出る 5 つとフッタがある",
                  all(title in last for title in ("SYSTEM", "CPU", "MEMORY", "NETWORK", "TOP PROCESS", "q:quit")), failures)
        if label == "arrow":
            check("arrow: 矢印キーの列の中の文字を別のキーとして拾わない（走ったまま）", "> RUNNING" in last, failures)
        if label == "resize":
            check("resize: 小さくすると文言を出し、戻すと画面を描き直す",
                  "TERMINAL TOO SMALL" in text and text.rfind(PANEL) > text.find("TERMINAL TOO SMALL"), failures)
    # 起動画面は 1.2 秒。0.2 秒でキーを押し、0.9 秒で終わらせても、パネルが描かれている
    text, status, _ = run(binary, [b"x", b"q"], settle=0.2)
    check("起動画面でキーを押すと飛ばす（起動画面が終わる前にパネルが出る）",
          PANEL in text and os.WIFEXITED(status) and os.WEXITSTATUS(status) == 0, failures)
    text, status, restored = run(binary, [], arguments=("--skip-boot", "--frames", "5", "--theme", "4"), settle=0.1)
    tail = text[text.rfind(LEAVE):]
    check("--frames 5: 5 フレームで exit 0・端末を戻した後に結果を 1 行",
          os.WIFEXITED(status) and os.WEXITSTATUS(status) == 0 and restored and "nene-pulse: 5 frames in" in tail, failures)
    check("--skip-boot --theme 4: 起動画面を出さず、背景色つきのテーマで描く",
          "press any key" not in text and "48;5;16" in text, failures)
    version = subprocess.run([binary, "--version"], capture_output=True, text=True, stdin=subprocess.DEVNULL)
    check("--version は版を 1 行出して exit 0", version.returncode == 0 and re.fullmatch(r"nene-pulse \d+\.\d+\.\d+\n", version.stdout) is not None, failures)
    usage = subprocess.run([binary, "--help"], capture_output=True, text=True, stdin=subprocess.DEVNULL)
    check("--help は使い方を出して exit 0", usage.returncode == 0 and "--skip-boot" in usage.stdout, failures)
    for arguments in (["--theme", "9"], ["--frames", "0"], ["--frames"], ["--nope", "1"]):
        bad = subprocess.run([binary, *arguments], capture_output=True, text=True, stdin=subprocess.DEVNULL)
        check(f"間違った起動オプション {' '.join(arguments)} は exit 2 で理由を 1 行",
              bad.returncode == 2 and bad.stderr.count("\n") == 1, failures)
    off = subprocess.run([binary], capture_output=True, text=True, stdin=subprocess.DEVNULL)
    check("端末の外からは exit 1 で理由を 1 行", off.returncode == 1 and off.stderr.count("\n") == 1, failures)
    print(f"smoke: 失敗 {len(failures)} 件")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
