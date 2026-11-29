<#
.SYNOPSIS
    Reports whether each file of the pack is present, the right build, and whether the logs agree.

.DESCRIPTION
    Reads manifest.csv, hashes what is on disk, then prints the last lines of the five logs this
    pack writes. A paste of this output is enough for anyone to diagnose a failed install.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$Game,
    [int]$TailLines = 8
)

$ErrorActionPreference = 'Continue'
$pack     = Split-Path -Parent $PSScriptRoot
$manifest = Join-Path $pack 'manifest.csv'

if (-not (Test-Path -LiteralPath (Join-Path $Game 'GTAIV.exe'))) {
    Write-Host "no GTAIV.exe in $Game" -ForegroundColor Red
    exit 1
}

$gameExe = Get-Item -LiteralPath (Join-Path $Game 'GTAIV.exe')
Write-Host ''
Write-Host ("GTAIV.exe {0}  {1}" -f $gameExe.VersionInfo.FileVersion, (Get-FileHash $gameExe.FullName -Algorithm SHA256).Hash.Substring(0,16)) -ForegroundColor Cyan

if (-not (Test-Path -LiteralPath $manifest)) {
    Write-Host "manifest.csv missing; run from the pack folder" -ForegroundColor Yellow
    exit 1
}

$rows = Import-Csv $manifest |
        Where-Object { $_.Required -eq 'Y' -and $_.SHA256 -match '^[0-9A-Fa-f]{64}$' }
$missing = 0; $wrong = 0

Write-Host ''
Write-Host '=== files ===' -ForegroundColor Cyan
foreach ($r in $rows) {
    $p = Join-Path $Game $r.Path
    if (-not (Test-Path -LiteralPath $p)) {
        Write-Host ("  {0,-46} MISSING" -f $r.Path) -ForegroundColor Red
        $missing++
        continue
    }
    $h = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash
    if ($h -eq $r.SHA256) {
        Write-Host ("  {0,-46} ok        {1}" -f $r.Path, $r.Source)
    } else {
        Write-Host ("  {0,-46} DIFFERENT {1} -> got {2}" -f $r.Path, $r.Source, $h.Substring(0,16)) -ForegroundColor Yellow
        $wrong++
    }
}

Write-Host ''
Write-Host ("missing: {0}   different build: {1}" -f $missing, $wrong) -ForegroundColor $(if ($missing -or $wrong) { 'Yellow' } else { 'Green' })

$logs = @(
    'ReShade.log',
    'dlss5-feed.log',
    'host64\dlss5-feed-host.log',
    'ScriptHookDotNet.log',
    'LibertyLoadout.log',
    "Liberty's Legacy\Liberty's Legacy.log"
)

Write-Host ''
foreach ($l in $logs) {
    $p = Join-Path $Game $l
    Write-Host "=== $l ===" -ForegroundColor Cyan
    if (Test-Path -LiteralPath $p) {
        $i = Get-Item -LiteralPath $p
        Write-Host ("  {0:N0} bytes, modified {1}" -f $i.Length, $i.LastWriteTime)
        Get-Content -LiteralPath $p -Tail $TailLines | ForEach-Object { "  $_" }
    } else {
        Write-Host '  absent' -ForegroundColor Yellow
    }
    Write-Host ''
}

Write-Host 'What healthy looks like:' -ForegroundColor Cyan
Write-Host '  host log : feature ready: <w>x<h> DLAA flags=74 / neural feature active'
Write-Host '  feed log : [feed32] frame 600 delivered / feed CPU 0.4x ms/frame'
Write-Host '  scriptlog: Ass.net.dll, Businesses.net.dll, RobberyMod.net.dll'
Write-Host ''
Write-Host 'See docs/VERIFY.md for the exact numbers that matter.' -ForegroundColor DarkGray
