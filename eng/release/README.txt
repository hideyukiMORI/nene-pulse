NeNe Pulse @VERSION@ (Linux x86_64)
===================================

A terminal system monitor for Linux and WSL2. CPU, memory, network and processes are read straight from /proc
and drawn as six neon panels (system, CPU, memory, network, top processes, history), with digital rain falling
behind the history graph. Five 256-colour themes, 30 frames a second, and only the cells that changed are written.

Requirements: Linux on x86_64 with glibc 2.35 or newer (Ubuntu 22.04 or later),
for example Ubuntu on WSL2 in Windows Terminal. Swift is not needed (the standard library is linked statically).

Download and verify
-------------------
1. Download these two files from the GitHub Release into one folder:
     nene-pulse-@VERSION@-linux-x86_64.tar.gz
     SHA256SUMS
2. Verify (it must say OK):
     sha256sum --check SHA256SUMS
3. Extract and run:
     tar -xzf nene-pulse-@VERSION@-linux-x86_64.tar.gz
     ./nene-pulse-@VERSION@-linux-x86_64/nene-pulse

Keys
----
  q        quit (Ctrl+C works too)
  space    pause and resume
  r        reset the history
  + -      sampling interval
  t        next colour theme (5 themes)
  c m      sort the processes by CPU or by memory
  [ ]      rain density

Options
-------
  --skip-boot   start without the boot screen
  --theme N     0 Neon Green, 1 Cyberpunk, 2 Amber CRT, 3 Ice Blue, 4 Digital Rain
  --frames N    draw N frames, print the timing to stderr, and exit
  --seed N      seed of the digital rain
  --help        print the usage and exit
  --version     print the version and exit

The terminal must be at least 80x24. Nothing is written to disk.

License: MIT (see LICENSE)
Source: https://github.com/hideyukiMORI/nene-pulse
