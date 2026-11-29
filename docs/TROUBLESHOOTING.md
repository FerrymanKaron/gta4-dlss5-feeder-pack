# Troubleshooting

Everything here was diagnosed on a real install, with the logs quoted. Start at the signature that
matches your symptom; the order is "most likely first".

---

## 1. `0xC0000005`, fault offset `0x79xx1A46` or `0x79xx16AD`, faulting module "unknown"

```
Faulting application name: GTAIV.exe, version: 1.2.0.59
Faulting module name: unknown, version: 0.0.0.0
Exception code: 0xc0000005
Fault offset: 0x79371a46
```

**What it is.** Execution attempted at an address outside every loaded module. In the minidump the
access-violation parameters read `param0 = 8` (execute) and `param1 = 0x79371a46`, and the address
resolves to nothing — there is no module containing it.

**Diagnostic detail that matters.** Across eight occurrences the *high* half of the address changes
every session (`79e1`, `798b`, `79ae`, `798f`, `7937`, `793c`, `7c3f`) while the low 16 bits stay
fixed at `1A46` or `16AD`. A rotating base with a constant offset is a jump through a corrupted
pointer: the offset came from real code, the base from freed or reused memory.

**What it is not.** It is not FusionFix (the crash reproduces with FusionFix absent), not ReShade
(two of the dumps contain no `dxgi.dll` at all), and not the shader stack (the faulting thread had a
system worker stack in `ntdll`/`KERNELBASE`).

**What to try.** Nothing here is a fix; these reduce frequency at best:

- Close the Steaam overlay for this game (its `gameoverlayrenderer.dll` was loaded in the crashing
  processes).
- Do not add more than one ASI plugin per session while diagnosing.
- If you get a dump, the `MINIDUMP_MODULE_LIST` plus the exception record is enough to check whether
  the address is still unmapped — that is how this was established.

---

## 2. GPU hang: `nvlddmkm stopped responding`, LiveKernelEvent 141

```
Display driver nvlddmkm stopped responding and has successfully recovered.   (System, event 4101)
Fault bucket LKD_0x141_Tdr:6_IMAGE_nvlddmkm.sys_Blackwell_3D
```

**What it is.** A TDR: the GPU stopped completing work within the OS timeout and the driver was
reset. The visible symptom is the machine appearing frozen for a few seconds — including the
desktop, because the reset covers the whole adapter.

**What it is not.** Not an OS crash. Check uptime before concluding: if `LastBootUpTime` predates
the event, nothing rebooted, and no bugcheck exists.

**What to try.** TDRs in this stack follow the `0xC0000005` crashes — the game dies while the GPU
still has work queued, and the reset is the aftermath. Fix the crash, not the TDR. Do **not** raise
`TdrDelay`; it converts a recoverable reset into a hard hang.

---

## 3. `0xC0000409` in `ucrtbase.dll+0x9C5F2`

```
Faulting module name: ucrtbase.dll, version: 10.0.22621.3593
Exception code: 0xc0000409
Fault offset: 0x0009c5f2
```

**What it is.** A fast-fail. The exception's first parameter is `5` = `FAST_FAIL_INVALID_ARG`: a CRT
call received an invalid argument and the process killed itself rather than continue. Same offset
on every occurrence, which means the same call site.

**What to try.** It correlates with memory pressure in a 32-bit process. Removing an ASI plugin,
lowering texture quality from High, or lowering `work_resolution` all reduce it in practice. Treat
it as a symptom of the process running out of room, not as a shader bug.

---

## 4. Game boots but the picture holds old frames / feels one frame behind

That is by design. `async_home=1` presents the previous neural result instead of waiting for the
current one. It costs one frame of latency and buys the frame-rate ceiling. Set `async_home=0` to
get same-frame behaviour back, at the cost of the game blocking whenever the host is late.

## 5. Overlay fights: deadlock at the legal screen, "stuck at legal, no music"

The 64-bit host presses **Home** by itself to bring its panel into view. If the game's ReShade is
bound to Home too, that press opens whatever *else* is on Home — with the Rockstar overlay
installed, the game deadlocks at the intro.

**Fix:** game ReShade overlay on **Insert** (`KeyOverlay=45`), host ReShade on **Home** (`36`), and
the Rockstar overlay disabled. Never the same key for two of them.

## 6. `host_window=1` steals focus

The host window is created topmost and grabs focus at the legal screen. Keep `host_window=0` and use
the cast panel (`cast_key`, default `u`) or the host's own Home key instead.

## 7. "Show the DLSS 5 panel in-game" crashes

That path composites the panel through the game's swapchain, which dgVoodoo does not support. Use
`host_window=1` in a windowed test, or the cast key, or read `host64\ReShade.ini` directly.

## 8. VRAM still says 512 MB

`-availablevidmem` and `-nomemrestrict` are ignored by this build. Only a proxy patch works, and
ExtendVidMem is the one that does. If it is installed and the number is still 512, delete
`SETTINGS.CFG` (back it up first) so the game rebuilds video settings against the new figure.

## 9. AO on the sky, AO inverted, AO stuck to the top of the screen

GloomAO's depth is being read with the wrong convention. Fix in the shader, not in the install:
`Depth Map` = DM0/DM1, then `Depth Map Offset`, then `Depth Map Flip`. If there is **no** AO at
all, the `[DEPTH]` block is missing from `ReShade.ini`.

## 10. A 0-thread `dlss5-feed-host64.exe` left behind

A killed session can leave a zombie host holding its own exe and the pipe name. It clears on reboot;
do not spend time trying to kill it. Consequence: you cannot reinstall `host64\` until then.

## 11. The game will not start at all

Remove proxies one at a time, in this order, testing after each:

1. `dsound.dll` — kills every `.asi`
2. `dinput8.dll` — ExtendVidMem
3. `dlss5-feed.addon32` — the Feeder add-on
4. `dxgi.dll` — ReShade
5. `d3d9.dll` — dgVoodoo (the game runs, but no D3D11, so no DLSS)

Whichever removal fixes it is your culprit, and the pack is designed so each one is independently
reversible.
