# Install

Nine stages, each with a gate. Do not skip a gate — if something breaks later, the gate you
skipped is the reason you cannot tell which piece broke it.

Throughout: `<GTAIV>` means `...\Grand Theft Auto IV\GTAIV\` — the folder with `GTAIV.exe` in it,
**not** the Steam install root.

---

## 0. Back up, and close the game

```powershell
$game = "D:\SteamLibrary\steamapps\common\Grand Theft Auto IV\GTAIV"
Copy-Item $game "D:\Backups\GTAIV-vanilla-1.2.0.59" -Recurse
Get-Process GTAIV, dlss5-feed-host64 -ErrorAction SilentlyContinue
```

Nothing can overwrite a DLL the game is holding, so a running game turns every step into an
exception.

## 1. dgVoodoo — `d3d9.dll`

Take `d3d9.dll` and `dgVoodoo.conf` from dgVoodoo 2.87.5's `MS\x86\` folder. Copy into `<GTAIV>`.
Set in `dgVoodoo.conf`:

```ini
OutputAPI               = d3d11_fl11_0
VRAM                    = 4096
FullScreenMode          = true
AppControlledScreenMode = true
WindowedAttributes      =
```

**Gate:** launch. The game should boot to the legal screen at your resolution. If the picture is
black, `OutputAPI` is wrong for your driver.

## 2. ReShade — `dxgi.dll`

ReShade 6.8.0, **32-bit**, **with add-on support**, installed as **`dxgi.dll`**. Never as
`d3d9.dll` — that slot is dgVoodoo.

Create `<GTAIV>\reshade-shaders\Shaders\` and `...\Textures\`. Copy `DLSS5_Feed.fx`,
`lumenite_*.fx` and `vort_Motion.fx` into `Shaders\`.

Set in `ReShade.ini`:

```ini
[INPUT]
KeyOverlay=45,0,0,0

[DEPTH]
DepthCopyBeforeClears=1
DepthCopyAtClearIndex=0
UseAspectRatioHeuristics=2
```

**Gate:** launch, press **Insert**. The ReShade overlay must appear. If it does not, ReShade is not
loading — check the file is named `dxgi.dll` and that you took the 32-bit build.

## 3. The Feeder — `dlss5-feed.addon32` + `host64\`

Copy the Feeder's `dlss5-feed.addon32`, `dlss5-feed.cfg`, `host64\dlss5-feed-host64.exe`,
`host64\renodx-dlss5.addon64` and `host64\ReShade.ini` in. Then apply `config\dlss5-feed.cfg` from
this pack (or edit yours):

```ini
enabled=1
work_resolution=100
work_upscale=0
async_home=1
host_window=0
create_delay=60
```

**Gate:** launch. `dlss5-feed.log` must reach `frame 600 delivered`, and
`host64\dlss5-feed-host.log` must contain `feature ready: <w>x<h> DLAA flags=74` and
`neural feature active (feature 18 created and evaluated)`. If the host log stops at
`NGX feature requirements`, your driver is too old for DLSS 5.

## 4. Preset

Copy `config\ReshadePreset.ini` to `<GTAIV>\ReshadePreset.ini`. Its essential lines:

```ini
PreprocessorDefinitions=DLSS5_MV_PROVIDER=3
Techniques=Lumenite_Kernel@lumenite_Kernel.fx,DLSS5_Feed@DLSS5_Feed.fx
```

`DLSS5_MV_PROVIDER=3` selects Lumenite_Kernel as the motion source. With the wrong provider the
shader still compiles and the image still moves — it just shudders, because the vectors are garbage.

**Gate:** in the overlay, `Lumenite_Kernel` and `DLSS5_Feed` are both ticked, in that order.

## 5. VRAM — `dinput8.dll`

Copy ExtendVidMem's `dinput8.dll` (x86, 40,960 bytes) into `<GTAIV>`.

**Gate:** Settings → Video now shows your real video memory instead of 512 MB, and Texture Quality
unlocks to **High**. Set it. If the game will not boot, delete `dinput8.dll` — that is the whole
rollback for this step.

## 6. GloomAO — ambient occlusion

Copy `GloomAO.fx` (AstrayFX) into `reshade-shaders\Shaders\`, then add to the preset:

```ini
Techniques=...,SSDO_Plus@GloomAO.fx
```

The technique is `SSDO_Plus`, not `GloomAO`. Put it **after** `DLSS5_Feed`.

**Gate:** the AO visibly sits on walls and under cars, not on the sky. If it is inverted or stuck
to the top of the screen, it is the `Depth Map` combo (DM0/DM1) in the shader settings, not a
broken install. Starting sliders: Sampling Radius 400–900, Total Power 0.8–1.0.

## 7. ASI loader — `dsound.dll`

Ultimate ASI Loader, `Ultimate-ASI-Loader.zip` (**not** `_x64`). Copy its `dsound.dll` into
`<GTAIV>`. It must be the 32-bit file: a 64-bit DLL cannot load into a 32-bit process.

**Gate:** launch, play one minute, quit. Then check that `ScriptHook.log` appears once you add the
next step. If the game no longer starts, delete `dsound.dll` — that disables every `.asi` at once
and nothing else.

## 8. Scripts and QoL

From the ScriptHookDotNet 1.7.1.8 CE archive, copy `ScriptHook.dll`, `ScriptHookDotNet.asi` and
`aCompleteEditionHook.asi` into `<GTAIV>`. Create `<GTAIV>\scripts\`.

| Mod | Files | Destination |
|---|---|---|
| Assassination Mod | `Ass.net.dll` | `scripts\` |
| Business 2.1 | `Businesses.net.dll`, `Businesses.ini` | `scripts\` |
| Robbery Mod V2 | `RobberyMod.net.dll` | `scripts\` |
| Liberty's Legacy 2.4.1 | `Liberty's Legacy.asi` + `Liberty's Legacy\` | `<GTAIV>\` (it reads `.\Liberty's Legacy\`) |
| Liberty Loadout 0.21.0 | `LibertyLoadout.asi`, `LibertyLoadout.ini`, `LibertyLoadout\` | `plugins\` |

Liberty's Legacy is built on Aru's ScriptHook, so it needs `ScriptHook.dll` even though Liberty
Loadout does not. Liberty Loadout's own readme says it stays inactive on an unsupported game
version and explains why in `LibertyLoadout.log`.

**Gate:** `ScriptHookDotNet.log` lists all three `.net.dll` files, `LibertyLoadout.log` reports the
wheel active, and `Liberty's Legacy\Liberty's Legacy.log` exists. In game: **Tab** = wheel,
**L** = flashlight, **F11** = trainer, payphone = assassination contract.

## 9. Popcycle (data only)

From Fidelity Popcycle's **`Normal install`** folder — not the Fusion overloader one — copy:

```
common\data\popcycle.dat        -> <GTAIV>\common\data\popcycle.dat
TLAD\common\data\popcycle.dat   -> <GTAIV>\TLAD\common\data\popcycle.dat
```

Then set **Vehicle Density to 100** in the video settings. The mod is balanced for maximum density;
below that, traffic thins out below intent.

**Gate:** traffic and pedestrians look more varied, TBoGT still spawns cars (a missing traffic
population in TBoGT is the classic sign of a bad popcycle).

---

## After the install

```powershell
powershell -ExecutionPolicy Bypass -File .\installer\Verify-Pack.ps1 -Game "<GTAIV>"
```

Then cap your frame rate at **60** externally. Without FusionFix there is no in-game limiter, and
GTA IV's physics, cutscenes and ragdolls break above 60 fps.

## Rolling back

| Goal | Action |
|---|---|
| Disable every `.asi` at once | delete `dsound.dll` |
| Remove content mods and restore popcycle | delete `scripts\`, `plugins\`, the two trainer/wheel files, then restore both `popcycle.dat` |
| Undo everything except the game | restore the backup folder from step 0 |
