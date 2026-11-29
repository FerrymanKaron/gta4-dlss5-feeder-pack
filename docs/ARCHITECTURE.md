# Architecture — why every file is where it is

GTA IV is a 32-bit Direct3D 9 game from 2008. DLSS 5 is a 64-bit D3D12 feature that has to be
evaluated inside a process holding an NGX context. Those two facts cannot be reconciled inside one
process, so this pack does not try. It splits the work.

## The chain

```
GTAIV.exe  (32-bit, D3D9)
│
├─ d3d9.dll ............... dgVoodoo 2.87.5
│                           Implements D3D9 on top of D3D11. The game never sees real D3D9.
│
├─ dxgi.dll ............... ReShade 6.8.0 (x86, add-on build)
│                           Hooks the D3D11 device dgVoodoo created. Hosts effects and add-ons.
│   │
│   ├─ reshade-shaders\Shaders\DLSS5_Feed.fx
│   │      Runs first in the preset. Produces the motion-vector texture and DLSS mask.
│   │      Needs a motion provider: PreprocessorDefinitions=DLSS5_MV_PROVIDER=3
│   │      and Lumenite_Kernel enabled *above* it in the technique list.
│   │
│   ├─ dlss5-feed.addon32
│   │      Takes the frame, depth and motion vectors, pipes them to the host, and presents
│   │      the returned frame. Never blocks the game's present (async_home=1).
│   │
│   └─ SSDO_Plus@GloomAO.fx
│          Screen-space directional occlusion, applied *after* the neural pass.
│          Depth-only; needs the [DEPTH] block in ReShade.ini to see the real buffer.
│
└─ host64\dlss5-feed-host64.exe  (64-bit, separate process)
       ReShade 64-bit + renodx-dlss5.addon64 + NGX.
       Creates the D3D12 device, imports the shared textures over a named pipe
       (\\.\pipe\dlss5-feed.<pid>), evaluates feature 18 (neural rendering) + DLAA,
       and hands the result back as a shared texture.
```

Measured handshake, from `host64\dlss5-feed-host.log`:

```
[host] serving on \\.\pipe\dlss5-feed.25368 (frame backlog bounded to 6 messages)
[host] game pid 25368 connected (protocol v11, D3D11 client -- the game creates the shared textures)
[host] build: 2560x1440 color=28 output=28 hdr=0 inverted=1
[host] feature ready: 2560x1440 DLAA flags=74
[host] neural consumer outcome: neural feature active (feature 18 created and evaluated)
```

## The DLL slots — the part that decides everything

Windows resolves a proxy DLL by exact name, so each name has exactly one owner. This pack's layout:

| Name | Owner | Why it cannot be anything else |
|---|---|---|
| `d3d9.dll` | dgVoodoo 2 | The Feeder needs D3D11 to exist. dgVoodoo makes it exist. **FusionFix ships its own `d3d9.dll`, so FusionFix and this chain are mutually exclusive.** |
| `dxgi.dll` | ReShade 32-bit | ReShade must sit on the D3D11 device dgVoodoo creates, which is the DXGI path, not D3D9. |
| `dinput8.dll` | ExtendVidMem | The game reports 512 MB VRAM and ignores `-availablevidmem`. ExtendVidMem patches the check. |
| `dsound.dll` | Ultimate ASI Loader | `dinput8.dll` is taken by ExtendVidMem, so the ASI loader is renamed. UAL supports this; it also scans `plugins\`. |
| `winmm.dll`, `version.dll`, `xlive.dll` | free | Keep them free; nothing here needs them. |

Wrap the "one owner per name" rule around every install decision and most GTA IV modding
conflicts explain themselves.

## Why FusionFix is soft for most mods and hard for this pack

Read a mod's own requirements block, not the summary someone wrote about it. Liberty Loadout's page
says, verbatim:

```
Off-site requirements
  FusionFix                 Strongly recommended, but optional.
  Ultimate ASI Loader       Included with FusionFix.
```

That means: no FusionFix needed, and the loader it mentions is obtainable separately — which is
exactly what `dsound.dll` is. Whereas FusionFix *itself* cannot be installed here, because it
wants the `d3d9.dll` slot dgVoodoo occupies.

## Why the 32-bit game never calls NGX

The oneclick tool's native-DLSS path hooks the game's own `nvngx` calls, in-process. GTA IV is
32-bit, so that path is unavailable by design — its own documentation states 32-bit games are
"Feeder path only". The Feeder is therefore not a workaround for GTA IV; it is the only path.

## Design decisions worth knowing

- **Fullscreen, not borderless.** Borderless produced a host window without a swapchain and the
  panel path crashed. Exclusive fullscreen is what this pack is verified on.
  `FullScreenMode = true`, `WindowedAttributes = ` empty, `AppControlledScreenMode = true`.
- **`work_resolution=100`.** Native-resolution neural work. Lower it to 85 if the host starves;
  do not lower it pre-emptively, the image quality loss is visible.
- **`async_home=1`.** The game presents the *previous* neural result instead of waiting for the
  current one. One frame of latency, hidden by temporal history, and it is what stops the game
  blocking when the host stalls.
- **Overlay on Insert, not Home.** The 64-bit host presses **Home** itself to open its own panel.
  If the game's ReShade is also on Home, that keystroke opens the Rockstar overlay instead and the
  intro deadlocks. Keep the game on Insert; the host keeps Home.
- **GloomAO after the neural pass.** Effects before `DLSS5_Feed` change what the model sees;
  effects after polish its output. `Lumenite_Kernel` must stay above `DLSS5_Feed` regardless,
  because the Feeder reads its motion output.
