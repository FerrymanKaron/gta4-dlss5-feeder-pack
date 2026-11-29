<#
.SYNOPSIS
    Removes everything Install-Pack.ps1 added and restores the files it replaced.

.DESCRIPTION
    Two kinds of change have to be undone:
      - files that did not exist before (delete them; -WhatIf shows the list)
      - files that were replaced (popcycle.dat, and any config the installer overwrote)

    Replacements are restored from <pack>\backup\, written by the installer. A backup taken before
    this pack was ever installed is the only completely safe route, and is step 0 of docs/INSTALL.md.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)] [string]$Game,
    [switch]$KeepQoL
)

$ErrorActionPreference = 'Continue'
$pack   = Split-Path -Parent $PSScriptRoot
$backup = Join-Path $pack 'backup'
$doIt   = -not $WhatIfPreference

if (-not (Test-Path -LiteralPath (Join-Path $Game 'GTAIV.exe'))) {
    Write-Host "no GTAIV.exe in $Game" -ForegroundColor Red
    exit 1
}
$proc = Get-Process GTAIV -ErrorAction SilentlyContinue
if ($proc) { Write-Host "GTAIV.exe is running (pid $($proc.Id)); close it first." -ForegroundColor Red; exit 1 }

# Files this pack adds. Order matters only for readability.
$added = @(
    'dsound.dll',
    'ScriptHook.dll',
    'ScriptHookDotNet.asi',
    'aCompleteEditionHook.asi',
    'scripts\Ass.net.dll',
    'scripts\Businesses.net.dll',
    'scripts\Businesses.ini',
    'scripts\RobberyMod.net.dll'
)
if (-not $KeepQoL) {
    $added += "Liberty's Legacy.asi"
    $added += 'plugins\LibertyLoadout.asi'
    $added += 'plugins\LibertyLoadout.ini'
}

$dirs = @()
if (-not $KeepQoL) {
    $dirs += "Liberty's Legacy"
    $dirs += 'plugins\LibertyLoadout'
    $dirs += 'plugins'
}

foreach ($rel in $added) {
    $p = Join-Path $Game $rel
    if (-not (Test-Path -LiteralPath $p)) { continue }
    if ($doIt) { Remove-Item -LiteralPath $p -Force; Write-Host "deleted: $rel" -ForegroundColor Green }
    else { Write-Host "would delete: $rel" }
}

foreach ($rel in $dirs) {
    $p = Join-Path $Game $rel
    if (-not (Test-Path -LiteralPath $p)) { continue }
    $left = Get-ChildItem -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue
    if ($left.Count -eq 0) {
        if ($doIt) { Remove-Item -LiteralPath $p -Force; Write-Host "removed empty folder: $rel" -ForegroundColor Green }
        else { Write-Host "would remove empty folder: $rel" }
    } else {
        Write-Host "kept folder (not empty): $rel" -ForegroundColor Yellow
    }
}

if ((Test-Path -LiteralPath (Join-Path $Game 'scripts')) -and
    -not (Get-ChildItem (Join-Path $Game 'scripts') -Force -ErrorAction SilentlyContinue)) {
    if ($doIt) { Remove-Item (Join-Path $Game 'scripts') -Force; Write-Host 'removed empty folder: scripts' }
}

# Restore anything the installer backed up.
if (Test-Path -LiteralPath $backup) {
    foreach ($f in Get-ChildItem $backup -Recurse -File) {
        $rel = $f.FullName.Substring($backup.Length).TrimStart('\')
        $dst = Join-Path $Game $rel
        if ($doIt) {
            New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
            Copy-Item -LiteralPath $f.FullName -Destination $dst -Force
            Write-Host "restored: $rel" -ForegroundColor Green
        } else { Write-Host "would restore: $rel" }
    }
} else {
    Write-Host ''
    Write-Host 'No backup\ folder: popcycle.dat was not restored.' -ForegroundColor Yellow
    Write-Host 'Restore it from your own pre-install copy, or verify the game in Steam.' -ForegroundColor Yellow
}

Write-Host ''
Write-Host 'Still installed by you, intentionally untouched:' -ForegroundColor DarkGray
Write-Host '  d3d9.dll (dgVoodoo), dxgi.dll (ReShade), dinput8.dll (ExtendVidMem),'
Write-Host '  dlss5-feed.* and host64\ (the Feeder). Remove those by hand if you want them gone.'
