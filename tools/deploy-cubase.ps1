<#
.SYNOPSIS
Copies this checkout's Cubase script (src/cubase/*.js) to STUDIO1's MIDI Remote
folder, then you click Reload Scripts in Cubase.

.DESCRIPTION
Before every deploy, the files currently on STUDIO1 are copied to
.deploy-backups/<timestamp>/ in this checkout (not in git). The first backup
ever taken is also kept as .deploy-backups/baseline/, which is the official
Melbourne Instruments copy that -Restore puts back.

The target is the SMB share that tools/studio1-setup.ps1 creates on STUDIO1.
It authenticates with the credential stored for STUDIO1 in this user's
Windows Credential Manager (cmdkey).

.PARAMETER Target
Folder to deploy to. Defaults to $env:ROTO_CUBASE_TARGET, else \\STUDIO1\ROTO-Cubase.

.PARAMETER Dev
Deploy with utils.js RELEASE = false, so the script logs verbose lines to
Cubase's MIDI Remote Script Console. The repo copy is not changed.

.PARAMETER Restore
Put the baseline (official) copy back instead of deploying this checkout.

.PARAMETER Status
Only compare the target with this checkout and show DEPLOYED.txt.
#>
[CmdletBinding()]
param(
    [string]$Target = $(if ($env:ROTO_CUBASE_TARGET) { $env:ROTO_CUBASE_TARGET } else { '\\STUDIO1\ROTO-Cubase' }),
    [switch]$Dev,
    [switch]$Restore,
    [switch]$Status
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$source = Join-Path $repo 'src\cubase'
$backupRoot = Join-Path $repo '.deploy-backups'
$baseline = Join-Path $backupRoot 'baseline'
$keepBackups = 20

if (-not (Test-Path -LiteralPath $Target)) {
    throw "Can't reach $Target. Is STUDIO1 on, and is its credential stored (cmdkey /list:STUDIO1)?"
}

# The upstream files (and the copies Melbourne Instruments' installer puts on
# STUDIO1) use LF; a Windows checkout has CRLF (core.autocrlf). Deploy and
# compare with LF so a deploy of upstream matches the installed files exactly.
function Get-LfBytes([string]$path) {
    $b = [IO.File]::ReadAllBytes($path)
    $out = New-Object System.Collections.Generic.List[byte] ($b.Length)
    for ($i = 0; $i -lt $b.Length; $i++) {
        if ($b[$i] -eq 13 -and $i + 1 -lt $b.Length -and $b[$i + 1] -eq 10) { continue }
        $out.Add($b[$i])
    }
    , $out.ToArray()
}

function Get-BytesHash([byte[]]$bytes) {
    [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($bytes)) -replace '-', ''
}

function Get-Hashes([string]$dir) {
    $h = @{}
    Get-ChildItem -LiteralPath $dir -File -Filter '*.js' | ForEach-Object {
        $h[$_.Name] = Get-BytesHash (Get-LfBytes $_.FullName)
    }
    $h
}

if ($Status) {
    $stamp = Join-Path $Target 'DEPLOYED.txt'
    if (Test-Path -LiteralPath $stamp) { Get-Content -LiteralPath $stamp } else { 'No DEPLOYED.txt on target: it holds a copy this script did not put there.' }
    $src = Get-Hashes $source
    $dst = Get-Hashes $Target
    foreach ($name in (@($src.Keys) + @($dst.Keys) | Sort-Object -Unique)) {
        $state = if (-not $dst.ContainsKey($name)) { 'missing on target' }
                 elseif (-not $src.ContainsKey($name)) { 'only on target' }
                 elseif ($src[$name] -eq $dst[$name]) { 'same' }
                 elseif ($name -eq 'utils.js') { 'differs (expected after a -Dev deploy)' }
                 else { 'differs' }
        '{0,-40} {1}' -f $name, $state
    }
    return
}

# Back up whatever is on the target now.
$ts = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = Join-Path $backupRoot $ts
New-Item -ItemType Directory -Path $backup -Force | Out-Null
Copy-Item -Path (Join-Path $Target '*') -Destination $backup -Recurse -Force
if (-not (Test-Path -LiteralPath $baseline)) {
    Copy-Item -LiteralPath $backup -Destination $baseline -Recurse
    Write-Host "Saved the target's current files as the baseline: $baseline"
}
Get-ChildItem -LiteralPath $backupRoot -Directory |
    Where-Object Name -ne 'baseline' | Sort-Object Name -Descending |
    Select-Object -Skip $keepBackups | Remove-Item -Recurse -Force

if ($Restore) {
    Copy-Item -Path (Join-Path $baseline '*') -Destination $Target -Recurse -Force
    $stamp = Join-Path $Target 'DEPLOYED.txt'
    if (Test-Path -LiteralPath $stamp) { Remove-Item -LiteralPath $stamp }
    # Files we added that the baseline doesn't have
    $base = Get-Hashes $baseline
    Get-ChildItem -LiteralPath $Target -File -Filter '*.js' | Where-Object { -not $base.ContainsKey($_.Name) } | ForEach-Object {
        Write-Host "Removing $($_.Name) (not in the baseline)"
        Remove-Item -LiteralPath $_.FullName
    }
    Write-Host "Restored the baseline to $Target. Click Reload Scripts in Cubase (Remote tab in the lower zone)."
    return
}

$files = Get-ChildItem -LiteralPath $source -File -Filter '*.js'
$expected = @{}
foreach ($f in $files) {
    $bytes = Get-LfBytes $f.FullName
    if ($Dev -and $f.Name -eq 'utils.js') {
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        $text = $utf8.GetString($bytes)
        $new = $text -replace '(?m)^const RELEASE = true\b', 'const RELEASE = false'
        if ($new -eq $text) { throw "Couldn't find 'const RELEASE = true' in utils.js; deploy without -Dev or update this script." }
        $bytes = $utf8.GetBytes($new)
    }
    [IO.File]::WriteAllBytes((Join-Path $Target $f.Name), $bytes)
    $expected[$f.Name] = Get-BytesHash $bytes
}

# Verify every file landed as intended.
$dst = Get-Hashes $Target
foreach ($f in $files) {
    if ($dst[$f.Name] -ne $expected[$f.Name]) {
        throw "$($f.Name) on the target doesn't match what was written."
    }
}

$commit = git -C $repo rev-parse --short HEAD
$branch = git -C $repo rev-parse --abbrev-ref HEAD
$dirty = if (git -C $repo status --porcelain -- src/cubase) { ' + uncommitted changes in src/cubase' } else { '' }
@(
    "Deployed $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') from $env:COMPUTERNAME"
    "Branch $branch, commit $commit$dirty"
    "Mode: $(if ($Dev) { 'dev (verbose log, RELEASE = false)' } else { 'release' })"
) | Set-Content -LiteralPath (Join-Path $Target 'DEPLOYED.txt') -Encoding utf8

Write-Host "Deployed $($files.Count) files ($branch @ $commit$dirty) to $Target$(if ($Dev) { ' in dev mode' })."
Write-Host "Now click Reload Scripts in Cubase on STUDIO1 (Remote tab in the lower zone)."
