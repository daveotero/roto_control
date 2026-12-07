#Requires -RunAsAdministrator
<#
.SYNOPSIS
One-time setup on STUDIO1 (the Cubase machine) so FlatlineServer can deploy the
ROTO-CONTROL Cubase script with tools/deploy-cubase.ps1.

.DESCRIPTION
Run it in an elevated PowerShell while signed in as the account that runs
Cubase. It:
  1. Finds the installed ROTO-CONTROL Cubase script and backs it up to
     Documents\ROTO-CONTROL script backups\.
  2. Creates a local account (default "rotodeploy") that can't sign in at the
     PC and is hidden from the sign-in screen. Its only rights are on the
     script folder.
  3. Gives that account Modify on the script folder only, and shares that
     folder (default share name "ROTO-Cubase") with Change access for that
     account only.

Nothing else on STUDIO1 is shared or changed. To undo everything:
  Remove-SmbShare -Name ROTO-Cubase; Remove-LocalUser -Name rotodeploy
(and the folder's extra permission entry goes away with the account).

If it finds the script somewhere unexpected, it stops before changing anything
and prints what it found.
#>
param(
    [string]$ShareName = 'ROTO-Cubase',
    [string]$DeployUser = 'rotodeploy',
    # Override if you run this elevated as a different user than the Cubase one.
    [string]$Documents = [Environment]::GetFolderPath('MyDocuments')
)

$ErrorActionPreference = 'Stop'
$scriptName = 'melbourne_instruments_roto_control.js'
$defaultTarget = Join-Path $Documents 'Steinberg\Cubase\MIDI Remote\Driver Scripts\Local\melbourne_instruments\roto_control'

Write-Host "Documents folder: $Documents"
Write-Host 'Looking for installed copies of the ROTO-CONTROL Cubase script...'
$roots = @(
    (Join-Path $Documents 'Steinberg'),
    (Join-Path $env:APPDATA 'Steinberg'),
    (Join-Path $env:ProgramData 'Steinberg'),
    (Join-Path $env:ProgramData 'Melbourne Instruments')
) | Where-Object { Test-Path -LiteralPath $_ }
$found = @($roots | ForEach-Object {
    Get-ChildItem -LiteralPath $_ -Recurse -File -Filter $scriptName -ErrorAction SilentlyContinue
})
$found | ForEach-Object { Write-Host "  found: $($_.FullName)" }

$local = @($found | Where-Object { $_.FullName -like '*\Driver Scripts\Local\*' })
if ($local.Count -gt 1) {
    throw 'More than one copy under Driver Scripts\Local. Send this output to the agent; nothing was changed.'
}
if ($local.Count -eq 1) {
    $target = $local[0].DirectoryName
}
elseif ($found.Count -gt 0) {
    throw "The script is installed, but not under Driver Scripts\Local. Send this output to the agent; nothing was changed."
}
else {
    Write-Host 'No installed copy found. Using the standard Local folder.'
    $target = $defaultTarget
    New-Item -ItemType Directory -Path $target -Force | Out-Null
}
Write-Host "Script folder: $target"

# 1. Back up the installed copy.
$backup = Join-Path $Documents ("ROTO-CONTROL script backups\original-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $backup -Force | Out-Null
Copy-Item -Path (Join-Path $target '*') -Destination $backup -Recurse -Force
Write-Host "Backed up the current files to: $backup"

# 2. Deploy account.
$pw = Read-Host "Choose a password for the '$DeployUser' account (you'll enter it once more on FlatlineServer)" -AsSecureString
$existing = Get-LocalUser -Name $DeployUser -ErrorAction SilentlyContinue
if ($existing) {
    Set-LocalUser -Name $DeployUser -Password $pw -PasswordNeverExpires $true
    Write-Host "Updated the password of the existing '$DeployUser' account."
}
else {
    # No group membership: without Users it has no right to sign in at the PC,
    # only network access to what it's granted below.
    New-LocalUser -Name $DeployUser -Password $pw -PasswordNeverExpires -UserMayNotChangePassword -AccountNeverExpires `
        -Description 'Deploys the ROTO-CONTROL Cubase script from FlatlineServer' | Out-Null
    Write-Host "Created the '$DeployUser' account."
}
foreach ($group in @(Get-LocalGroup)) {
    if (Get-LocalGroupMember -Group $group -Member $DeployUser -ErrorAction SilentlyContinue) {
        Write-Warning "'$DeployUser' is in the '$($group.Name)' group; it only needs network access. Remove it unless you added it on purpose."
    }
}
$hideKey = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\SpecialAccounts\UserList'
New-Item -Path $hideKey -Force | Out-Null
New-ItemProperty -Path $hideKey -Name $DeployUser -Value 0 -PropertyType DWord -Force | Out-Null

# 3. Folder permission and share.
$account = "$env:COMPUTERNAME\$DeployUser"
$acl = Get-Acl -LiteralPath $target
$rule = New-Object System.Security.AccessControl.FileSystemAccessRule($account, 'Modify', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
$acl.AddAccessRule($rule)
Set-Acl -LiteralPath $target -AclObject $acl
Write-Host "Gave $account Modify on the script folder."

$share = Get-SmbShare -Name $ShareName -ErrorAction SilentlyContinue
if ($share -and $share.Path -ne $target) {
    throw "A share named '$ShareName' already exists for $($share.Path). Rerun with -ShareName <other name>."
}
if (-not $share) {
    New-SmbShare -Name $ShareName -Path $target -ChangeAccess $account `
        -Description 'ROTO-CONTROL Cubase script, deployed from FlatlineServer' | Out-Null
    Write-Host "Shared the folder as \\$env:COMPUTERNAME\$ShareName (Change access for $account only)."
}
else {
    Grant-SmbShareAccess -Name $ShareName -AccountName $account -AccessRight Change -Force | Out-Null
    Write-Host "The share \\$env:COMPUTERNAME\$ShareName already existed; made sure $account has Change access."
}

Write-Host ''
Write-Host 'Done. Next: enter the same password on the card in the chat, so FlatlineServer stores it.'
