# Fix — 2026-11-29: the feeder panel that eats Alt+F4

One setting. No files replaced, no binaries touched.

## The change

`<game>\dlss5-feed.cfg`

```ini
# before
host_window=0

# after
host_window=2
```

Takes effect on the next launch — the add-on reads the file at startup. This pack now ships
`host_window=2` in `config/dlss5-feed.cfg`, so a fresh install starts windowless; the
`manifest.csv` row for that file carries its SHA256, and `installer/Verify-Pack.ps1` will tell you
whether your install has the fixed config or an older one.

## What the panel actually was

Not a window. It was the **cast**: the game's ReShade drawing a live copy of the 64-bit host's
window into the frame. The text it showed ("32-bit DLSS5 feeder — press Home here to tune DLSS5
neural rendering") is the host's placeholder banner, displayed when the host's own ReShade overlay
is closed.

The add-on describes the states itself:

```
the host runs without a window (host_window=2); nothing to cast
the host runs without a window because the game was exclusive fullscreen when it started;
switch the game to borderless and restart it for the panel
(or host_window=3 if a wrapper such as dgVoodoo only reports fullscreen)
```

`host_window=2` = the host runs windowless, so there is nothing to cast. No panel, nothing painted
over the game, nothing to Alt+F4.

## Why Alt+F4 hung the game

The cast panel registers its own input sink:

```
[host] cast wheel: raw-input sink registered; the wheel is forwarded to this window …
```

So the keystroke went to the panel instead of the game. Under exclusive fullscreen + dgVoodoo the
game does not recover its input/focus state afterwards — the Alt+F4 closed the panel and left the
game hung, which is exactly what was observed.

## What is lost

The in-game tuning panel. Its settings still exist as files:

- `dlss5-feed.cfg` — `work_resolution`, `settle_evals`, `async_home`, `hold_strength`, `cast_*`
- `host64\ReShade.ini` → `[RenoDX.DLSS5]` — `NeuralUplift`, `NREnableUpscaling`, `NRPreset`,
  `NRStyle`, `NRIntensity`, `NRNormGovernor`, …

The neural pass does not live in that panel; it runs on the host's present path.

## Also touched, then reverted

`host64\ReShade.ini` was temporarily set to `KeyOverlay=0,0,0,0` in an attempt to stop the panel.
That was the wrong lever — the panel is the cast, not the host overlay — so it was restored to:

```ini
[INPUT]
KeyOverlay=36,0,0,0
```

The host overlay is how the RenoDX panel is reached when `host_window=0` is set deliberately.

## Rollback

```ini
host_window=0
```

Restart, and the cast panel returns. Nothing else changes.

## Verify on next launch

Healthy, windowless host in `host64\dlss5-feed-host.log`:

```
[host] game pid <pid> connected (protocol v11, D3D11 client …)
[host] build: 2560x1440 color=28 output=28 hdr=0 inverted=1
[host] feature ready: 2560x1440 DLAA flags=74
[host] neural consumer outcome: neural feature active (feature 18 created and evaluated)
```

and **no** `disguise up: hidden window + D3D12 swapchain` line, **no** `the cast panel is on screen
in the game at …` line.

## Standing rule

Never Alt+F4 in this game. Quit through the pause menu — the exclusive-fullscreen handover under
dgVoodoo is fragile whether or not a panel is present.
