# Known issues

Written the way it actually is: what reproduces, what the evidence shows, what is still unknown.
If you fix one of these, you have improved the only DLSS 5 path that exists for this game.

---

## 1. Hang when the game is paused for a long time, or at startup with no gameplay frames

**Symptom.** Freeze on the pause menu after roughly a minute, and at startup before gameplay
begins. Reported specifically with neural rendering enabled; the same session with the Feeder
disabled did not reproduce it in the reporter's testing.

**Evidence we have.**

- Nothing. No dump, no Windows Error Reporting event, no bugcheck, no TDR at the moment of the
  hang. The process is gone afterwards, which is consistent with an external kill after a hang.
- The feed log stops mid-interval (`600 frames` lines stop) without a shutdown line, and the host
  log's last line is `this window is occluded (the game is in front of it)` — the host noticing its
  window became visible again, i.e. the game's fullscreen window stopped covering the screen.
- The Feeder exposes exactly one control aimed at static frames — `settle_evals`, which re-runs the
  same frame N extra times with zero motion. It costs `(N+1)x` the entire neural stack, ~32 ms per
  frame at N=1 on this hardware, so it is not a practical mitigation.

**Hypothesis, unproven.** Menus and the loading/legal screens present frames whose motion vectors
and depth carry no real motion. Something in the add-on's handoff path does not like that state, and
the game blocks rather than skip.

**What would settle it.** A reproduction with Process Monitor or a kernel dump attached, or
`settle_evals=1` proving that the static-frame path is the trigger (at the cost of half the frame
rate — acceptable as a *test*, not as a fix).

---

## 2. Pre-existing `0xC0000005` crashes and repeated GPU TDRs

Documented in detail in `TROUBLESHOOTING.md` §1 and §2. Summary of one 24-hour window on the
reference machine:

- 25 `Application Error` events for `GTAIV.exe`
- 12 `Display driver nvlddmkm stopped responding and has successfully recovered` events
- two distinct crash families: execute at an unmapped `0x79xx1A46` / `0x79xx16AD`, and
  `0xC0000409` fast-fail `FAST_FAIL_INVALID_ARG` inside `ucrtbase`

None of these are caused by this pack: they reproduce with the shader stack absent, and predate it.

**This is the most valuable thing to fix in the whole project.**

---

## 3. No FusionFix means no frame limiter, no skip-intro, no `update\` loader

Consequences, stated so nobody discovers them the hard way:

- **Frame limiter** — cap externally at 60 (RTSS or NVIDIA driver). Above 60, physics, cutscenes
  and ragdolls misbehave.
- **Skip intro / legal screens** — not possible.
- **`update\` mod loader** — every mod packaged as "Fusion overloader install" is unavailable, which
  is most modern GTA IV data mods.
- **Widescreen/HUD/shader fixes, crash fixes** — unavailable.

## 4. IV-SDK .NET does not support the Complete Edition

`ClonkAndre/IV-SDK-DotNet` issue #13, open since May 2024 and pinned. The blocker is hardcoded
memory addresses per game build; the maintainer's own last update is *"Nothing has progressed so
far sadly."*

Everything built on it is therefore out: **Liberty Tweaks**, Project Thunder, VAmbience, IV-Presence,
BetterRaceIV, CloudFixIV. Liberty Tweaks alone is ~50 features of systemic QoL, and only two of them
have Complete Edition replacements (shoulder swap, weapon/radio wheel).

**A CE port of IV-SDK .NET is the highest-leverage contribution anyone could make to GTA IV
modding.** The maintainer has already proposed making the address table a config file; the work is
finding the addresses for 1.2.0.59.

## 5. Real-time global illumination is not in this pack

Marty's RTGI is paid and cannot be redistributed. The free path (qUINT's `qUINT_rtgi.fx`) is also
not free: that file ships only with Pascal Gilcher's GI package. Nexus 446's "Filmic Raytracing"
preset references it, and additionally uses `DRME@MotionEstimation.fx`, which **does not compile on
ReShade 6.8**:

```
error X3020: cannot sample from a texture that is also used as render target
```

So RTGI here is a "bring your own paid shader" situation, and even then it must run *after*
`DLSS5_Feed` and with motion vectors disabled unless you also fix the motion estimation.

**Free depth-only alternatives that do work:** also from AstrayFX —
`GloomAO.fx` (this pack uses it, cheap) and `RadiantGI.fx` (screen-space GI, heavier, single file,
`#if exists "VRS_Map.fxh"` guards make it self-contained).

## 6. Host processes can outlive the game

A killed session may leave a 0-thread `dlss5-feed-host64.exe` holding its exe and the pipe name. Only
a reboot clears it. Consequence: no reinstalling `host64\` until then.

## 7. The in-game DLSS 5 panel cannot be used with dgVoodoo

`Show the DLSS 5 panel in-game` composites through the game's swapchain and crashes under dgVoodoo.
The old workaround was the cast key or `host_window=1` — but the cast panel registers its own
raw-input sink and swallows Alt+F4, which hangs the game under exclusive fullscreen.

This pack now ships `host_window=2`: the host runs windowless, so there is nothing to cast and
nothing to click. Tune through the files instead — `config/dlss5-feed.cfg` and
`host64\ReShade.ini` (`[RenoDX.DLSS5]`).

See [fixes/2026-11-29-host-window-cast-panel.md](fixes/2026-11-29-host-window-cast-panel.md) for
the evidence, the rollback and the log lines that confirm a healthy windowless host.

## 8. Verified only at 2560×1440 on one GPU

FP16/NGX paths, VRAM figures and frame times will differ on other cards. If your driver rejects
feature 18, the host log says so explicitly — check that line before assuming the pack is broken.

---

# Help wanted

1. **IV-SDK .NET for 1.2.0.59.** Unlocks Liberty Tweaks and the whole modern QoL catalogue.
2. **The pause/startup hang (§1).** Reproduce it with a tool that can see the block: Process
   Monitor, a full dump, or `settle_evals=1` as a differential test.
3. **The `0x79xx1A46` crash family (§2).** A dump with symbols would probably identify it in
   minutes; nobody has done it yet.
4. **A FusionFix coexistence path.** Impossible with two `d3d9.dll` owners — but a FusionFix build
   that outputs through a differently-named proxy, or a dgVoodoo build that daisy-chains instead of
   replacing, would solve it for everyone.
5. **RTGI integration notes** for someone who owns the paid shader and is willing to document the
   correct preset order and settings.
6. **Test reports from other GPUs/drivers**, with the host log's first 40 lines and the feed log's
   first 10 — that pair is enough to classify any failure.
