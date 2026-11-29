# Verify

Two ways: read the five logs yourself, or run `installer\Verify-Pack.ps1` and read its report.
The script checks file presence and hashes; the logs are the only proof that things actually run.

## The five logs

| Log | Written by | Healthy looks like |
|---|---|---|
| `ReShade.log` | ReShade (game) | `Initializing crosire's ReShade version '6.8.0.2156' (32-bit) loaded from ...DXGI.DLL`, `Successfully compiled '...DLSS5_Feed.fx'`, `Successfully compiled '...GloomAO.fx'` |
| `dlss5-feed.log` | Feeder add-on (32-bit) | `[feed32] frame 600 delivered (2560x1440, reset=0)` and `feed CPU 0.4x ms/frame` repeat forever |
| `host64\dlss5-feed-host.log` | Feeder host (64-bit) | `feature ready: <w>x<h> DLAA flags=74`, `neural feature active (feature 18 created and evaluated)`, `frame N evaluated (0 presents skipped ...)` |
| `ScriptHookDotNet.log` | .NET script host | `Ass.net.dll`, `Businesses.net.dll`, `RobberyMod.net.dll` listed |
| `LibertyLoadout.log` | Liberty Loadout | version accepted, wheel active |

## The three numbers that matter

```
[host] frame 14400 evaluated (0 presents skipped so far, 0 owed, DLSS GPU 15.76 ms/frame)
[host]   pace: 17.90 ms/evaluate (55.9/s), 1.00 presents per evaluate, client queued 0 ahead
[feed32] 600 frames: feed CPU 0.45 ms/frame | frame interval 18.71 ms (53.4 fps)
```

- **`presents skipped` must stay 0.** Anything else means the game is presenting frames the host
  never evaluated — the picture will hold old frames.
- **`1.00 presents per evaluate`.** Below 1 means the host is ahead; above 1.5 means the game is
  outrunning the neural pass.
- **`ring waited`** climbs roughly 17 ms per frame here. That is the host waiting for the client,
  which is correct. It is not a stall.

## Bad signs and what they mean

| Line | Meaning |
|---|---|
| `lease_probe=STARVED`, `nr[evals=0]` | The neural pass is not running at all; the game is presenting un-evaluated frames. Usually the host died or the driver rejected the feature. |
| `ring waited 18000 ms over 900 frames` and rising fast | The host is the bottleneck. Drop `work_resolution` to 85. |
| `feature 18 ... 0xBAD00012 (NotImplemented)` followed by nothing | Driver too old for neural rendering. Update, or accept DLSS upscaling only. |
| `present probe rebased: the feed was paused for N ms` | The add-on saw presents while the feed was paused. Normal after alt-tab; suspect if it repeats every frame. |
| `[feed32] enabled=0: ...` | The addon is disabled in the overlay. |
| `motion-vector provider ... is installed but DISABLED` | `Lumenite_Kernel` is below `DLSS5_Feed` or unticked. Vectors are zero; the image shudders. |
| `DLSS5_Feed.fx textures not found` | Preset order or provider is wrong; the shader never ran. |

## Runtime script

```powershell
powershell -ExecutionPolicy Bypass -File .\installer\Verify-Pack.ps1 `
    -Game "D:\SteamLibrary\steamapps\common\Grand Theft Auto IV\GTAIV"
```

It reports, per component: present / absent, size, hash match against `manifest.csv`, and then
prints the last lines of each log so a paste into an issue is enough to diagnose.
