# payload\ — optional, and mostly empty for a reason

This folder is where a fork would put binaries it has **permission** to redistribute. As shipped it
is empty.

## Why

Nexus-hosted mods (Fidelity Popcycle, Liberty Loadout) may not be re-uploaded elsewhere under
Nexus's terms. Several other authors (the Feeder, Liberty's Legacy, the mission scripts) publish no
licence at all, and silence is not permission. Shipping those files would get this repository taken
down — and would be the wrong thing to do anyway.

`CREDITS.md` lists every component with its licence status. `manifest.csv` has a
`Redistributable` column: `Y` means "free to include", `N` means "user must download".

## If you get permission

1. Ask the author, keep the answer.
2. Record it in `PERMISSIONS.md` here — who, what file, what they said, the date.
3. Put the files under `payload\` mirroring the game folder, e.g.:

```
payload\
    dsound.dll
    plugins\LibertyLoadout.asi
    common\data\popcycle.dat
```

4. `Install-Pack.ps1` looks in `payload\` before `-Source`, so anything here is used automatically.

## The free-to-share ones

These are already `Redistributable = Y` and could be committed to this repository directly:

| File | Licence | Condition |
|---|---|---|
| `dsound.dll` (Ultimate ASI Loader) | MIT | attribution |
| `d3d9.dll` (dgVoodoo) | freeware | unmodified, keep dgVoodoo's docs |
| `GloomAO.fx` (AstrayFX) | CC BY-ND 4.0 | credit the author, **do not modify** |
| this pack's scripts, docs, configs | MIT | as in `LICENSE` |

ReShade is generally redistributable with attribution but check its current licence before
committing a binary. If in doubt, leave it out — the installer works fine without it.
