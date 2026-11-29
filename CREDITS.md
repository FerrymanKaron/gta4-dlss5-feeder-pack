# Credits and licence status

This pack is glue: configuration, automation, documentation and diagnosis. Every mod in it was
written by someone else and remains theirs. Nothing here is bundled — you download each piece from
its author, and `manifest.csv` proves you got the right bytes.

## The neural rendering chain

| Piece | Author / project | Where |
|---|---|---|
| DLSS 5 Feeder (`dlss5-feed.addon32`, `host64\`, `DLSS5_Feed.fx`) | the DLSS 5 Feeder project | distributed with the Feeder release; **licence not stated in the distributed files** — ask the author before mirroring |
| RenoDX DLSS 5 add-on (`renodx-dlss5.addon64`) | RenoDX project | GitHub, open source |
| ReShade 6.8.0 | crosire | https://reshade.me — redistribution generally permitted with attribution; this pack does not bundle it |
| dgVoodoo 2.87.5 | Dege | https://www.dege.freeweb.hu — freeware; unmodified redistribution allowed, keep its docs |
| NVIDIA NGX / DLSS | NVIDIA | shipped with the driver |

## VRAM and loader layer

| Piece | Author | Notes |
|---|---|---|
| ExtendVidMem (`dinput8.dll`) | colistro123 | https://github.com/colistro123/GTAIV_ExtendVidMem |
| Ultimate ASI Loader (`dsound.dll`) | ThirteenAG | https://github.com/ThirteenAG/Ultimate-ASI-Loader — MIT |
| ScriptHook 0.5.1 | Aru (Alexander Blade distribution) | https://www.dev-c.com/gtaiv |
| ScriptHookDotNet 1.7.1.8 CE build | HazardX, CE build by Tomasak | https://github.com/Tomasak/gta4_scripthookdotnet |
| Complete Edition hook (`aCompleteEditionHook.asi`) | LMS | bundled inside the ScriptHookDotNet CE release |

## Shaders

| Shader | Author | Licence |
|---|---|---|
| `lumenite_Kernel.fx`, LumeniteFX set | LumeniteFX | check the shader header before redistributing |
| `GloomAO.fx` | Jose Negrete (BlueSkyDefender), AstrayFX | **CC BY-ND 4.0** — copy and redistribute unmodified with credit; no derivatives |
| `DLSS5_Feed.fx` | ships with the Feeder | as the Feeder |

## Content and quality of life

| Mod | Author | Notes |
|---|---|---|
| Assassination Mod | odiomoratti, updated build | original: gta4-mods.com script 11273 |
| Business 2.1 | original author (unattributed in the archive) | archive carries no licence text |
| Robbery Mod V2 | original author (unattributed in the archive) | archive carries no licence text |
| Fidelity Popcycle | Chunk | Nexus 405 — **Nexus terms forbid redistribution**; download from Nexus |
| Liberty's Legacy Trainer | KonstantinosTourtsakis | GTAForums topic 973091 — author's terms apply |
| Liberty Loadout | Delusional94 | Nexus 1226 — **Nexus terms forbid redistribution**; download from Nexus |

## Why nothing is bundled

Two hard rules decided this:

1. **Nexus Mods' terms do not permit redistributing a mod elsewhere.** Fidelity Popcycle and
   Liberty Loadout are Nexus-hosted, so a pack that ships them could be taken down — and rightly.
2. Several authors (Feeder, Liberty's Legacy, the two mission scripts) publish no licence at all.
   Silence is not permission.

If you want a binary-bundled fork, ask each author first and record their answer in
`payload\PERMISSIONS.md`. Anything marked "permission granted" can go in `payload\`, and
`Install-Pack.ps1` will use it automatically.

## This repository's own work

The PowerShell installer, the documentation, the configuration values and the diagnostic write-ups
are released under the MIT licence in `LICENSE`. That covers *this repo only* — it grants nothing
over the third-party software it configures.
