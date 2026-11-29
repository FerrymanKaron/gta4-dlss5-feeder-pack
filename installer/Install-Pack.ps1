<#
.SYNOPSIS
    Installs the GTA IV DLSS 5 Feeder + Content pack into a game folder.

.DESCRIPTION
    Stage 1-4 (dgVoodoo, ReShade, the Feeder, the preset) are copied only when you point the
    script at an extracted copy of them, because those authors' files are not redistributed here.
    Stages 5-9 (ExtendVidMem, ASI loader, script hook, content, QoL, popcycle) are installed from
    the archives you downloaded, discovered by name in -Source.

    Every destination that already exists is backed up to <pack>\backup\<relative path> first.
    Nothing is deleted. The game must be closed.

.EXAMPLE
    .\Install-Pack.ps1 -Game "D:\SteamLibrary\steamapps\common\Grand Theft Auto IV\GTAIV" `
                       -Source "$env:USERPROFILE\Downloads"

.EXAMPLE
    .\Install-Pack.ps1 -Game "<GTAIV>" -Source "<Downloads>" -ReShade "<extracted ReShade 6.8 x86>" `
                       -Feeder "<extracted Feeder 1.17.0>" -DgVoodoo "<extracted dgVoodoo MS\x86>" -WhatIf
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$Game,
    [Parameter(Mandatory)] [string]$Source,
    [string]$ReShade,
    [string]$Feeder,
    [string]$DgVoodoo,
    [switch]$SkipPopcycle,
    [switch]$SkipQoL,
    [switch]$WhatIf
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$pack     = Split-Path -Parent $PSScriptRoot
$config   = Join-Path $pack 'config'
$backup   = Join-Path $pack 'backup'
$payload  = Join-Path $pack 'payload'
$manifest = Join-Path $pack 'manifest.csv'
$logPath  = Join-Path $pack 'install-log.txt'
$script:steps = @()

function Say([string]$text, [string]$level = 'info') {
    $line = "[{0}] {1}" -f $level.ToUpper().PadRight(4), $text
    $script:steps += $line
    Write-Host $line
}

function Resolve-Archive([string]$pattern, [string]$optional = $null) {
    # payload\ wins over Source: it is the user's own bundle of files they chose to keep together.
    foreach ($dir in @($payload, $Source)) {
        if (-not (Test-Path -LiteralPath $dir)) { continue }
        $hit = Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue |
               Where-Object { $_.Name -like $pattern } | Select-Object -First 1
        if ($hit) { return $hit.FullName }
    }
    if ($optional) { Say "not found (optional): $pattern" 'warn'; return $null }
    throw "archive not found: '$pattern' in $Source (or in payload\)"
}

function Backup-Destination([string]$path) {
    if (-not (Test-Path -LiteralPath $path)) { return }
    $rel = $path.Substring($Game.Length).TrimStart('\')
    $dst = Join-Path $backup $rel
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    Copy-Item -LiteralPath $path -Destination $dst -Force
    Say "backed up: $rel"
}

function Install-File([string]$from, [string]$rel) {
    $dst = Join-Path $Game $rel
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    Backup-Destination $dst
    if ($WhatIf) { Say "would install: $rel" 'whatif'; return }
    Copy-Item -LiteralPath $from -Destination $dst -Force
    Say "installed: $rel"
}

function Extract-Entry($zipPath, [string]$entryName, [string]$outFile) {
    $za = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
    try {
        $e = $za.Entries | Where-Object { $_.FullName -eq $entryName }
        if (-not $e) { throw "entry '$entryName' not found in $zipPath" }
        New-Item -ItemType Directory -Force (Split-Path $outFile) | Out-Null
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e, $outFile, $true)
    } finally { $za.Dispose() }
}

function Assert-Hash([string]$rel) {
    if (-not (Test-Path -LiteralPath $manifest)) { return }
    $row = Import-Csv $manifest | Where-Object { $_.Path -eq $rel -and $_.SHA256 -match '^[0-9A-Fa-f]{64}$' } | Select-Object -First 1
    if (-not $row) { return }
    $dst = Join-Path $Game $rel
    if (-not (Test-Path -LiteralPath $dst)) { return }
    $have = (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash
    if ($have -eq $row.SHA256) { Say "hash ok: $rel" }
    else { Say "HASH MISMATCH: $rel (expected $($row.SHA256.Substring(0,16))..., got $($have.Substring(0,16))...) -- you have a different build" 'warn' }
}

# ---------------------------------------------------------------- preconditions
if (-not (Test-Path -LiteralPath (Join-Path $Game 'GTAIV.exe'))) {
    throw "no GTAIV.exe in '$Game'. Point -Game at the folder that contains it (…\Grand Theft Auto IV\GTAIV)."
}
$proc = Get-Process GTAIV -ErrorAction SilentlyContinue
if ($proc) { throw "GTAIV.exe is running (pid $($proc.Id)). Close the game first; files are locked." }
Say "target: $Game"

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('dlss5pack-' + [guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Force $tmp | Out-Null

try {
    # ------------------------------------------------------------ stage 1: dgVoodoo
    if ($DgVoodoo) {
        Install-File (Join-Path $DgVoodoo 'd3d9.dll') 'd3d9.dll'
        Install-File (Join-Path $config 'dgVoodoo.conf') 'dgVoodoo.conf'
        Say "dgVoodoo config is the pack's tuned copy (exclusive fullscreen, VRAM=4096)" 'warn'
    } else {
        Say 'MANUAL stage 1: dgVoodoo d3d9.dll + dgVoodoo.conf (see docs/INSTALL.md)' 'manual'
    }

    # ------------------------------------------------------------ stage 2: ReShade
    if ($ReShade) {
        Install-File (Join-Path $ReShade 'ReShade32.dll') 'dxgi.dll'
        Install-File (Join-Path $config 'ReShade.ini') 'ReShade.ini'
        Install-File (Join-Path $config 'ReShade2.ini') 'ReShade2.ini'
        foreach ($fx in @('DLSS5_Feed.fx', 'GloomAO.fx', 'lumenite_Kernel.fx', 'lumenite_LSAO.fx',
                          'lumenite_QuantAO.fx', 'lumenite_RTAO.fx', 'lumenite_SSSR.fx',
                          'lumenite_TRAA.fx', 'lumenite_AnamorphicBloom.fx', 'lumenite_QuantMotion.fx',
                          'vort_Motion.fx')) {
            $src = Join-Path $ReShade "reshade-shaders\Shaders\$fx"
            if (Test-Path -LiteralPath $src) { Install-File $src "reshade-shaders\Shaders\$fx" }
        }
    } else {
        Say 'MANUAL stage 2: ReShade 6.8 x86 as dxgi.dll + reshade-shaders (see docs/INSTALL.md)' 'manual'
    }

    # ------------------------------------------------------------ stage 3: Feeder
    if ($Feeder) {
        Install-File (Join-Path $Feeder 'dlss5-feed.addon32') 'dlss5-feed.addon32'
        Install-File (Join-Path $Feeder 'host64\dlss5-feed-host64.exe') 'host64\dlss5-feed-host64.exe'
        $addon64 = Join-Path $Feeder 'host64\renodx-dlss5.addon64'
        if (Test-Path -LiteralPath $addon64) { Install-File $addon64 'host64\renodx-dlss5.addon64' }
        Install-File (Join-Path $config 'dlss5-feed.cfg') 'dlss5-feed.cfg'
        Install-File (Join-Path $config 'host64-ReShade.ini') 'host64\ReShade.ini'
    } else {
        Say 'MANUAL stage 3: dlss5-feed.addon32 + host64\ (see docs/INSTALL.md)' 'manual'
    }

    # ------------------------------------------------------------ stage 4: preset
    Install-File (Join-Path $config 'ReshadePreset.ini') 'ReshadePreset.ini'

    # ------------------------------------------------------------ stage 5: ExtendVidMem
    $ev = Resolve-Archive '*ExtendVidMem*.zip' -optional 'x'
    if ($ev) {
        Extract-Entry $ev 'GTAIV_ExtendVidMem-master/Release/dinput8.dll' (Join-Path $tmp 'dinput8.dll')
        Install-File (Join-Path $tmp 'dinput8.dll') 'dinput8.dll'
    } else {
        Say 'MANUAL stage 5: ExtendVidMem dinput8.dll (see docs/INSTALL.md)' 'manual'
    }

    # ------------------------------------------------------------ stage 6: ASI loader
    $ual = Resolve-Archive 'Ultimate-ASI-Loader*.zip' -optional 'x'
    if (-not $ual) { $ual = Resolve-Archive 'dsound-Win*.zip' -optional 'x' }
    if ($ual) {
        $za = [System.IO.Compression.ZipFile]::OpenRead($ual)
        $entry = $za.Entries | Where-Object { $_.Name -eq 'dsound.dll' } | Select-Object -First 1
        if ($entry) {
            [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $tmp 'dsound.dll'), $true)
            $za.Dispose()
            Install-File (Join-Path $tmp 'dsound.dll') 'dsound.dll'
        } else {
            $za.Dispose()
            Say "no dsound.dll inside $ual -- take the plain (32-bit) Ultimate ASI Loader zip" 'warn'
        }
    } else {
        Say 'MANUAL stage 6: Ultimate ASI Loader dsound.dll (see docs/INSTALL.md)' 'manual'
    }

    # ------------------------------------------------------------ stage 7: script hook
    $scdn = Resolve-Archive 'scripthookdotnet*.zip' -optional 'x'
    if ($scdn) {
        foreach ($name in @('ScriptHook.dll', 'ScriptHookDotNet.asi', 'aCompleteEditionHook.asi')) {
            Extract-Entry $scdn $name (Join-Path $tmp $name)
            Install-File (Join-Path $tmp $name) $name
        }
    } else {
        Say 'MANUAL stage 7: ScriptHook + ScriptHookDotNet CE (see docs/INSTALL.md)' 'manual'
    }

    # ------------------------------------------------------------ stage 8: content
    $ass = Resolve-Archive '*assassination*.zip' -optional 'x'
    if ($ass) { Extract-Entry $ass 'Ass.net.dll' (Join-Path $tmp 'Ass.net.dll'); Install-File (Join-Path $tmp 'Ass.net.dll') 'scripts\Ass.net.dll' }

    $biz = Resolve-Archive '*Business*.zip' -optional 'x'
    if ($biz) {
        Extract-Entry $biz 'Business 2.1/Businesses.net.dll' (Join-Path $tmp 'Businesses.net.dll')
        Extract-Entry $biz 'Business 2.1/Businesses.ini'    (Join-Path $tmp 'Businesses.ini')
        Install-File (Join-Path $tmp 'Businesses.net.dll') 'scripts\Businesses.net.dll'
        Install-File (Join-Path $tmp 'Businesses.ini')     'scripts\Businesses.ini'
    }

    $rob = Resolve-Archive '*Robbery*.rar' -optional 'x'
    if ($rob) {
        $unrar = @('C:\Program Files\WinRAR\UnRAR.exe', 'C:\Program Files (x86)\WinRAR\UnRAR.exe') |
                 Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if ($unrar) {
            & $unrar x -o+ -y $rob "$tmp\" 'RobberyMod.net.dll' | Out-Null
            if (Test-Path (Join-Path $tmp 'RobberyMod.net.dll')) {
                Install-File (Join-Path $tmp 'RobberyMod.net.dll') 'scripts\RobberyMod.net.dll'
            } else { Say 'RobberyMod.net.dll did not extract' 'warn' }
        } else { Say 'WinRAR/UnRAR not found -- extract RobberyMod.net.dll yourself into scripts\' 'warn' }
    }

    # ------------------------------------------------------------ stage 8b: QoL
    if (-not $SkipQoL) {
        $ll = Resolve-Archive '*Legacy*.zip' -optional 'x'
        if ($ll) {
            Expand-Archive -LiteralPath $ll -DestinationPath "$tmp\legacy" -Force
            $asi = Get-ChildItem "$tmp\legacy" -Filter 'Liberty*Legacy.asi' -Recurse | Select-Object -First 1
            if ($asi) { Install-File $asi.FullName "Liberty's Legacy.asi" }
            $folder = Get-ChildItem "$tmp\legacy" -Directory | Where-Object { $_.Name -like "Liberty's Legacy" } | Select-Object -First 1
            if ($folder) {
                foreach ($f in Get-ChildItem $folder.FullName -Recurse -File) {
                    $rel = "Liberty's Legacy\" + $f.FullName.Substring($folder.FullName.Length).TrimStart('\')
                    Install-File $f.FullName $rel
                }
            }
        }

        $lo = Resolve-Archive '*LibertyLoadout*.zip' -optional 'x'
        if ($lo) {
            Expand-Archive -LiteralPath $lo -DestinationPath "$tmp\loadout" -Force
            foreach ($f in Get-ChildItem "$tmp\loadout" -File) {
                Install-File $f.FullName ("plugins\" + $f.Name)
            }
            $dir = Get-ChildItem "$tmp\loadout" -Directory | Where-Object { $_.Name -eq 'LibertyLoadout' } | Select-Object -First 1
            if ($dir) {
                foreach ($f in Get-ChildItem $dir.FullName -Recurse -File) {
                    $rel = 'plugins\LibertyLoadout\' + $f.FullName.Substring($dir.FullName.Length).TrimStart('\')
                    Install-File $f.FullName $rel
                }
            }
        }
    }

    # ------------------------------------------------------------ stage 9: popcycle
    if (-not $SkipPopcycle) {
        $pop = Resolve-Archive '*Popcycle*.7z' -optional 'x'
        if ($pop) {
            $popDir = Join-Path $tmp 'popcycle'
            New-Item -ItemType Directory -Force $popDir | Out-Null
            & tar.exe -xf $pop -C $popDir 'Fidelity Popcycle - By Chunk/Normal install' 2>$null
            $root = Join-Path $popDir 'Fidelity Popcycle - By Chunk\Normal install'
            if (Test-Path $root) {
                Install-File (Join-Path $root 'common\data\popcycle.dat') 'common\data\popcycle.dat'
                Install-File (Join-Path $root 'TLAD\common\data\popcycle.dat') 'TLAD\common\data\popcycle.dat'
                Say 'set Vehicle Density to 100 in the video settings (popcycle is balanced for max)' 'manual'
            } else { Say 'popcycle archive did not extract with tar.exe -- Windows 11 tar is required' 'warn' }
        }
    }

    # ------------------------------------------------------------ verify
    Say '--- hash verification against manifest.csv ---'
    foreach ($rel in @('d3d9.dll', 'dxgi.dll', 'dinput8.dll', 'dsound.dll', 'dlss5-feed.addon32',
                       'host64\dlss5-feed-host64.exe', 'ScriptHook.dll', 'ScriptHookDotNet.asi',
                       'aCompleteEditionHook.asi', "Liberty's Legacy.asi", 'plugins\LibertyLoadout.asi',
                       'scripts\Ass.net.dll', 'scripts\Businesses.net.dll', 'scripts\RobberyMod.net.dll',
                       'common\data\popcycle.dat', 'TLAD\common\data\popcycle.dat')) {
        Assert-Hash $rel
    }
}
finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    $script:steps | Set-Content $logPath -Encoding UTF8
    Write-Host ''
    Write-Host "written: $logPath"
    Write-Host 'next: launch once, quit, then run installer\Verify-Pack.ps1'
}
