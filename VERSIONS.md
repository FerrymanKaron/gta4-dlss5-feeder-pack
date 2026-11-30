# Pinned versions and hashes

Every file this pack depends on, with the exact bytes the setup was verified against.
If your file has a different SHA256, you have a different build — stop and re-read
`docs/INSTALL.md` rather than guessing.

`manifest.csv` is the machine-readable version of this page.

## Game and core chain

| Component | Version | File in game folder | Bytes | SHA256 |
|---|---|---|---|---|
| GTA IV CE | 1.2.0.59 | `GTAIV.exe` | 17,425,752 | `08759A5516F9837920EA504436236BBAB89D0826A8E4D04FF106345177B5345D` |
| dgVoodoo 2 | 2.87.5 (file 4.9.0.904) | `d3d9.dll` | 482,304 | `6A0CA214784BE04B7C8B547105AA9D79ACF4DC26C0B6F8702B437DDCA54058B2` |
| ReShade | 6.8.0.2156, 32-bit, add-on build | `dxgi.dll` | 4,398,080 | `DA430E0A9C6EECEFA0D1B27D05E16C426FB5D04E808B194D914EAAC4B31BC0F8` |
| ExtendVidMem | master, x86, MinHook static | `dinput8.dll` | 40,960 | `DA42D72C8B69E5586E86405559B6B1B1D275300B3C87E29E78A1D2F21494517E` |
| DLSS 5 Feeder (32-bit half) | 1.17.0 | `dlss5-feed.addon32` | 189,952 | `BFE24218BE719CF5B91D829283953432907922333280931B755D83AC793FD8B2` |
| DLSS 5 Feeder (64-bit host) | 1.17.0 | `host64\dlss5-feed-host64.exe` | 169,472 | `C835754277A0590780D846443F314A83A30E2D2815EE0B2F7C18F1A24F252936` |

Runtime reported by the host at startup (for comparison when yours differs):

```
NGX runtime nvngx_dlss.dll: 310.9.1.0, NVIDIA Deep Learning SuperSampling
feature 18 (neural rendering) -> created and evaluated
feature ready: 2560x1440 DLAA flags=74
```

## Shaders

| Shader | Origin | Bytes | SHA256 |
|---|---|---|---|
| `DLSS5_Feed.fx` | ships with the Feeder | 52,600 | `C4BA1610DF8E1593FAA7C203D6D0517058D3A8ECF2DFDA18CA67849844391456` |
| `lumenite_Kernel.fx` | LumeniteFX | 51,216 | `DC44D101C568A8492606884037C86059A31B844FD5E144E733FB70DABC91F25C` |
| `GloomAO.fx` | AstrayFX (BlueSkyDefender) | 46,468 | `2E12DA4DB539229F40C29679CEFACDAB8FC2E7DE95EE381DFAACAB5470A3CE53` |

## VRAM / ASI layer

| Component | Version | File | Bytes | SHA256 |
|---|---|---|---|---|
| Ultimate ASI Loader | latest release, Win32 `dsound` variant | `dsound.dll` | 8,836,272 | `FB4424B1927E447C64D097BD78DB0CE5805AE1E4B28307CABDB92A037EDCBEFA` |
| ScriptHook (Aru) | 0.5.1 | `ScriptHook.dll` | 336,384 | `2B10866A374B52F8550F7D0E416B3550F9B58F9DC839F62C938197FE9F56FA8E` |
| ScriptHookDotNet | 1.7.1.8 (CE build) | `ScriptHookDotNet.asi` | 647,168 | `AB8E7652A53A82C00018EB85D6FB5DB7F47197513F16B5959771B4CA2D8D4D3B` |
| Complete Edition hook | bundled with SCDN 1.7.1.8 (LMS) | `aCompleteEditionHook.asi` | 20,480 | `D2D2A2F1D6BEAF06DAD5999085AA59FBE8F7380EF73F27F1553386A84F9430DA` |

## Content and QoL

| Mod | Version | File | Bytes | SHA256 |
|---|---|---|---|---|
| Assassination Mod | updated build of odiomoratti 0.6 | `scripts\Ass.net.dll` | 43,008 | `5D6D2623B2F4D7073FC2434C1297D164252BA7BFBD7E32EEDDA757C820E85CEE` |
| Business | 2.1 | `scripts\Businesses.net.dll` | 81,920 | `91EC09B34A0FA939FE025E3CDCE6E71449BD1E63CC82A61220A5F5143CBE30AD` |
| Business config | 2.1 | `scripts\Businesses.ini` | 3,699 | `39C226F1921C2899251B94D5E704127802D507897C701BE4E31062A9EB68F9AF` |
| Robbery Mod | V2 | `scripts\RobberyMod.net.dll` | 13,824 | `700587EA051762BDA68FF2F5ED03DEC3EAEB95EC4AF941426A813F511214ECCF` |
| Fidelity Popcycle | 1.0 (Feb 2024 files) | `common\data\popcycle.dat` | 594,837 | `C404CFD5FE30736980BE12F0B5CE78A389812D0860463F679A3F185503A58654` |
| Fidelity Popcycle (TLAD) | 1.0 | `TLAD\common\data\popcycle.dat` | 594,618 | `CD05E5FBBACDA3CA96BCE1789E41A92EE709B037D87034E006FECCE33F8E3FC1` |
| Liberty's Legacy | 2.4.1 | `Liberty's Legacy.asi` | 1,883,648 | `D6653B5D5AF031670B15EE4D61967AC215604ED4D0BD13DB331B599C5D328733` |
| Liberty Loadout | 0.21.0 | `plugins\LibertyLoadout.asi` | 3,261,952 | `A8AAFE9398648768CA3B5D18854336F0ACF2093D256BB5BCA8DF3D03061B2885` |
| Liberty Loadout config | 0.21.0 | `plugins\LibertyLoadout.ini` | 22,626 | `B6CC53F6871EB16EF2D11F46420513CCC9E278D9EB47E859715976979BDDF0AB` |

## Pack configuration

Files this pack authors itself, pinned so `installer/Verify-Pack.ps1` can tell a current install
from an older one.

| File | Bytes | SHA256 | Notes |
|---|---|---|---|
| `dlss5-feed.cfg` | 417 | `2AD0762F34D3361397F5DE5600F98A5254202779EA9EC76D057561D8E973B823` | ships `host_window=2` |

`host_window=2` is the 2026-11-29 fix for the cast panel that registered a raw-input sink, swallowed
Alt+F4 and hung the game under exclusive fullscreen with dgVoodoo. The host now runs windowless, so
there is no panel to cast. Rollback, evidence and the healthy log lines:
[`docs/fixes/2026-11-29-host-window-cast-panel.md`](docs/fixes/2026-11-29-host-window-cast-panel.md).

`config/*` is stored byte-exact in Git (`.gitattributes`) so this hash survives a clone on any
platform. A mismatch here means the file was edited locally, not that the download is corrupt.

## Measured behaviour

Numbers from the verified session, for anyone comparing:

```
[host] feature ready: 2560x1440 DLAA flags=74
[host] frame 14400 evaluated (0 presents skipped, 0 owed, DLSS GPU 15.76 ms/frame)
       pace: 17.90 ms/evaluate (55.9/s), 1.00 presents per evaluate, client queued 0 ahead
[feed32] 600 frames: feed CPU 0.45 ms/frame | frame interval 18.71 ms (53.4 fps) | feed is 3% of the frame
```

With GloomAO enabled the same scene held 56–57 fps over 43,200 frames and shut down cleanly.
