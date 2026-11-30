# GTA IV — DLSS 5 Neural Rendering + Content pack

A working, documented **Grand Theft Auto IV: The Complete Edition (1.2.0.59)** setup that runs
**DLSS 5 neural rendering** through the DLSS 5 Feeder, on top of dgVoodoo, with ReShade shaders,
a fixed VRAM budget, and a small content/QoL layer — all without touching the game's files
beyond two data files.

Verified on the machine this was built on: **2560×1440, 51–57 fps, DLSS GPU ~15.7 ms/frame,
feed CPU 0.45 ms/frame, 14,400+ frames continuous**. Logs and hashes are in `VERSIONS.md`.

<p align="center"><em>This pack ships configuration, automation and knowledge — not other people's binaries.</em></p>

---

## What this pack actually is

There is no single "DLSS 5 mod for GTA IV". It is a chain of six pieces, each with one job, and it
only works when each piece sits in the right slot:

```
GTAIV.exe (32-bit, Direct3D 9)
   └─ d3d9.dll         dgVoodoo 2          D3D9 -> D3D11 translation
       └─ dxgi.dll     ReShade 6.8 (x86)   effects + add-on host
           ├─ dlss5-feed.addon32           feeds frames to the 64-bit host over a named pipe
           ├─ DLSS5_Feed.fx                builds motion vectors + mask  (provider 3 = Lumenite_Kernel)
           └─ SSDO_Plus@GloomAO.fx         ambient occlusion after the neural pass
               └─ host64\dlss5-feed-host64.exe (64-bit ReShade + RenoDX DLSS 5 add-on)
                   └─ nvngx_dlss.dll       NVIDIA NGX: feature 18 (neural rendering) + DLAA
```

That is the whole trick: **the 32-bit game never calls NGX.** It hands textures to a 64-bit sibling
process that does, and gets the result back. Everything else in this repo exists to keep that
handshake alive.

Read `docs/ARCHITECTURE.md` for why each file must be where it is, and `docs/TROUBLESHOOTING.md`
for the crash signatures this configuration was diagnosed through.

## What you get

| Area | Contents |
|---|---|
| Neural rendering | DLSS 5 Feeder 1.17.0 (addon32 + host64 + RenoDX DLSS 5 add-on), tuned `dlss5-feed.cfg` |
| Wrapper | dgVoodoo 2.87.5 config: exclusive fullscreen, `VRAM = 4096`, `OutputAPI = d3d11` |
| Post-processing | ReShade 6.8.0 x86 on `dxgi.dll`, overlay on **Insert**, `[DEPTH]` block that makes depth shaders work |
| Shaders | `DLSS5_Feed.fx` + `Lumenite_Kernel` (motion source) + **GloomAO** (free SSDO, installed and wired) |
| VRAM | ExtendVidMem `dinput8.dll` — turns the fake 512 MB into your real budget; unlocks High textures |
| Content | Assassination Mod, Business 2.1, Robbery Mod V2 (ScriptHookDotNet), Fidelity Popcycle |
| QoL | Liberty's Legacy trainer (`F11`), Liberty Loadout weapon/radio wheel (`Tab`), flashlight (`L`) |
| Automation | `installer/Install-Pack.ps1`, `Verify-Pack.ps1`, `Uninstall-Pack.ps1` |

## Hard requirements

- **GTA IV: The Complete Edition, build 1.2.0.59** (Steam AppID 12210). `GTAIV.exe` SHA256 starts
  `08759A5516F98379`. This has **not** been tested on 1.0.7.0/1.0.8.0 and the Feeder path is
  CE-specific in practice.
- **An NVIDIA RTX GPU with a driver new enough for DLSS 5** (NGX 310.9.1 was used here).
- **Windows 11** (tested on 22631). Nothing here is version-sensitive beyond the driver.
- **You supply the third-party archives** — see `docs/INSTALL.md`. Nothing redistributable is
  bundled; every file is pinned by SHA256 in `manifest.csv` so you can prove you have the right one.

## Why not FusionFix?

Because there is exactly one `d3d9.dll`, and this stack's owner is dgVoodoo. FusionFix ships its
own D3D9 wrapper, so the two cannot coexist — and plenty of "needs FusionFix" mods are only
*recommending* it, not requiring it. `docs/ARCHITECTURE.md` explains how to tell the difference
before you install anything.

The consequence is real and stated plainly in `docs/KNOWN-ISSUES.md`: no frame limiter, no
skip-intro, no `update\` mod loader, and no IV-SDK .NET mods (which is why Liberty Tweaks cannot
run here).

## Quick start

1. Copy the game folder somewhere safe — 25 GB free is enough for one backup.
2. Read `docs/INSTALL.md` and follow it in order. Each stage has a log gate; do not skip a gate.
3. Put your downloaded archives in one folder and run:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\installer\Install-Pack.ps1 `
       -Game "D:\SteamLibrary\steamapps\common\Grand Theft Auto IV\GTAIV" `
       -Source "$env:USERPROFILE\Downloads"
   ```
4. Launch once, then run `installer\Verify-Pack.ps1` and read its report.
5. Cap your frame rate at **60** externally (RTSS or the NVIDIA driver). GTA IV's physics and
   cutscenes break above 60 and there is no FusionFix limiter here.

## Known issues, honestly

The pause/menu hang, the recurring GPU TDRs and the `0xC0000005` crashes at `0x79xx1A46` are all
documented in `docs/KNOWN-ISSUES.md`, with the evidence that exists and the evidence that does not.
They predate every mod in this pack and they are **not** caused by the shader stack. If you can
fix one, that is the single most useful contribution you could make.

One that *was* ours is already fixed: the feeder's cast panel used to hijack Alt+F4 and hang the
game under exclusive fullscreen. The host now runs windowless (`host_window=2`), so there is no
panel to click. See [docs/fixes/2026-11-29-host-window-cast-panel.md](docs/fixes/2026-11-29-host-window-cast-panel.md).
Quit through the pause menu regardless — never Alt+F4 in this game.

## Credits

Every mod here belongs to its author. See `CREDITS.md` for names, links and licence status, and
`LICENSE` for what this repository itself claims (the automation and documentation only).

## Contributing

`docs/KNOWN-ISSUES.md` ends with a "help wanted" list: the IV-SDK .NET CE port, the Feeder's
static-frame hang, RTGI integration, and a FusionFix coexistence path. Pull requests that add
evidence (logs, dumps, hashes) are worth more than pull requests that add files.
