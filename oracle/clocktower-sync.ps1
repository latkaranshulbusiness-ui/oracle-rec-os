<#
.SYNOPSIS
  Clocktower / Oracle Manual Sync & Joined-Bundle CLI (Windows PowerShell)
.DESCRIPTION
  Syncs your local Oracle workspace with Google Drive's "Clocktower" folder via rclone,
  or packs/unpacks all Oracle files into a single joined "clocktower-bundle.md" file.
.USAGE
  .\clocktower-sync.ps1 setup                 # Configure rclone remote "gdrive" once
  .\clocktower-sync.ps1 push  -LocalDir ...   # Push local Oracle folder -> Drive Clocktower
  .\clocktower-sync.ps1 pull  -LocalDir ...   # Pull Drive Clocktower -> local Oracle folder
  .\clocktower-sync.ps1 pack  -LocalDir ...   # Pack local folder into one joined clocktower-bundle.md
  .\clocktower-sync.ps1 unpack -BundleFile ... -LocalDir ... # Unpack joined bundle back to files
  .\clocktower-sync.ps1 uninstall -LocalDir ... # Push final state to Drive, then remove local Oracle mirror
#>

param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet("setup", "push", "pull", "pack", "unpack", "uninstall")]
    [string]$Action,

    [string]$LocalDir = "$HOME\workspace\oracle",
    [string]$RemoteName = "gdrive",
    [string]$DriveFolder = "Clocktower",
    [string]$BundleFile = "$HOME\Desktop\clocktower-bundle.md"
)

$ErrorActionPreference = "Stop"

function Ensure-Rclone {
    if (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
        Write-Host "Installing rclone via winget..." -ForegroundColor Cyan
        winget install -e --id Rclone.Rclone
        Write-Host "Restart PowerShell after install if 'rclone' is not yet on PATH." -ForegroundColor Yellow
        exit 0
    }
}

switch ($Action) {
    "setup" {
        Ensure-Rclone
        Write-Host "Starting Google Drive OAuth setup for remote '$RemoteName'..." -ForegroundColor Cyan
        rclone config create $RemoteName drive
        Write-Host "Testing connection to ${RemoteName}:${DriveFolder}..." -ForegroundColor Cyan
        rclone lsf "${RemoteName}:${DriveFolder}"
    }

    "push" {
        Ensure-Rclone
        if (-not (Test-Path $LocalDir)) { throw "LocalDir not found: $LocalDir" }
        Write-Host "Pushing $LocalDir -> ${RemoteName}:${DriveFolder} (copy/update newer)..." -ForegroundColor Cyan
        rclone copy $LocalDir "${RemoteName}:${DriveFolder}" --update --progress
        Write-Host "Push complete." -ForegroundColor Green
    }

    "pull" {
        Ensure-Rclone
        New-Item -ItemType Directory -Force -Path $LocalDir | Out-Null
        Write-Host "Pulling ${RemoteName}:${DriveFolder} -> $LocalDir (copy/update newer)..." -ForegroundColor Cyan
        rclone copy "${RemoteName}:${DriveFolder}" $LocalDir --update --progress
        Write-Host "Pull complete." -ForegroundColor Green
    }

    "pack" {
        if (-not (Test-Path $LocalDir)) { throw "LocalDir not found: $LocalDir" }
        $resolvedRoot = (Resolve-Path $LocalDir).Path
        $files = Get-ChildItem -Path $resolvedRoot -Recurse -File | Where-Object {
            $_.Extension -in @(".md", ".txt", ".json", ".yaml", ".yml", ".html", ".css", ".js")
        } | Sort-Object FullName

        $sb = [System.Text.StringBuilder]::new()
        [void]$sb.AppendLine("# Clocktower Joined State Bundle")
        [void]$sb.AppendLine("Exported: $(Get-Date -Format o)")
        [void]$sb.AppendLine("Source: $resolvedRoot")
        [void]$sb.AppendLine("")

        foreach ($f in $files) {
            $rel = $f.FullName.Substring($resolvedRoot.Length).TrimStart('\', '/').Replace('\', '/')
            [void]$sb.AppendLine("=== FILE: $rel ===")
            [void]$sb.AppendLine((Get-Content -Raw -Path $f.FullName))
            [void]$sb.AppendLine("=== END FILE ===")
            [void]$sb.AppendLine("")
        }

        [System.IO.File]::WriteAllText($BundleFile, $sb.ToString(), [System.Text.UTF8Encoding]::new($false))
        Write-Host "Packed $($files.Count) file(s) into $BundleFile" -ForegroundColor Green
    }

    "unpack" {
        if (-not (Test-Path $BundleFile)) { throw "BundleFile not found: $BundleFile" }
        New-Item -ItemType Directory -Force -Path $LocalDir | Out-Null
        $lines = Get-Content -Path $BundleFile
        $currentRel = $null
        $buf = [System.Collections.Generic.List[string]]::new()
        $count = 0

        foreach ($line in $lines) {
            if ($line -match '^=== FILE: (.+) ===$') {
                $currentRel = $Matches[1].Trim()
                $buf.Clear()
            } elseif ($line -eq '=== END FILE ===' -and $null -ne $currentRel) {
                $target = Join-Path $LocalDir ($currentRel -replace '/', '\')
                $parent = Split-Path -Parent $target
                New-Item -ItemType Directory -Force -Path $parent | Out-Null
                [System.IO.File]::WriteAllText($target, ($buf -join "`n"), [System.Text.UTF8Encoding]::new($false))
                $count++
                $currentRel = $null
            } elseif ($null -ne $currentRel) {
                $buf.Add($line)
            }
        }
        Write-Host "Unpacked $count file(s) into $LocalDir" -ForegroundColor Green
    }

    "uninstall" {
        if (Test-Path $LocalDir) {
            if (Get-Command rclone -ErrorAction SilentlyContinue) {
                Write-Host "Pushing final local changes to ${RemoteName}:${DriveFolder} before removal..." -ForegroundColor Cyan
                rclone copy $LocalDir "${RemoteName}:${DriveFolder}" --update --progress
            } else {
                Write-Host "rclone not installed; creating safety backup bundle at $BundleFile before removal..." -ForegroundColor Yellow
                & $PSCommandPath pack -LocalDir $LocalDir -BundleFile $BundleFile
            }
            Remove-Item -Recurse -Force -Path $LocalDir
            Write-Host "Removed local mirror: $LocalDir" -ForegroundColor Green
        } else {
            Write-Host "Local mirror already absent: $LocalDir" -ForegroundColor Yellow
        }
        Write-Host "Oracle offline on this device. Cloud Clocktower untouched." -ForegroundColor Green
    }
}
