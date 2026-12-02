<#
.SYNOPSIS
Installs the Antigravity global rule, 12 curated global skills, and optional
local MCP/CLI companions on Windows (PowerShell 5.1+).

.EXAMPLE
.\install.ps1
Installs config/GEMINI.md and the 12 global skills into ~/.gemini/config/.

.EXAMPLE
.\install.ps1 -WithTools -WithMcp
Also installs rtk-oss (v1.2.1), uv + serena-agent, and merges mcp_config.template.json.

.EXAMPLE
.\install.ps1 -ProjectDir "C:\path\to\repo" -ProjectSkills threejs-fundamentals,threejs-materials
Copies selected project-only skills into <ProjectDir>\.agents\skills\.
#>
[CmdletBinding()]
param(
    [switch]$WithMcp,
    [switch]$WithTools,
    [string]$ProjectDir,
    [string[]]$ProjectSkills
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CfgRoot = Join-Path $env:USERPROFILE ".gemini\config"
$TargetSkillsDir = Join-Path $CfgRoot "skills"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

function Expand-TemplateValue {
    param([string]$Value)
    if ($null -eq $Value) { return $null }
    $userHome = $env:USERPROFILE
    $appData = $env:APPDATA
    $expanded = $Value.Replace("{{USER_HOME}}", $userHome).Replace("{{APPDATA}}", $appData)
    return $expanded.Replace("/", "\")
}

function Expand-ObjectStrings {
    param($Obj)
    if ($Obj -is [string]) {
        return (Expand-TemplateValue $Obj)
    }
    if ($Obj -is [System.Collections.IList]) {
        $list = @()
        foreach ($item in $Obj) {
            $list += (Expand-ObjectStrings $item)
        }
        return ,$list
    }
    if ($Obj -is [PSCustomObject]) {
        $ht = [ordered]@{}
        foreach ($prop in $Obj.PSObject.Properties) {
            $ht[$prop.Name] = Expand-ObjectStrings $prop.Value
        }
        return [PSCustomObject]$ht
    }
    return $Obj
}

function Add-ToUserPath {
    param([string]$DirPath)
    $curPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if (-not $curPath) { $curPath = "" }
    $entries = @()
    foreach ($e in ($curPath -split ";")) {
        $trimmed = $e.Trim()
        if ($trimmed) { $entries += $trimmed }
    }
    $normTarget = [System.IO.Path]::GetFullPath($DirPath).TrimEnd("\").ToLowerInvariant()
    $already = $false
    foreach ($e in $entries) {
        try {
            if ([System.IO.Path]::GetFullPath($e).TrimEnd("\").ToLowerInvariant() -eq $normTarget) {
                $already = $true
                break
            }
        } catch {}
    }
    if (-not $already) {
        $newPath = ($entries + @($DirPath)) -join ";"
        [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
        $env:Path = "$env:Path;$DirPath"
        Write-Host "  [+] Added $DirPath to User Path."
    } else {
        Write-Host "  [=] $DirPath already in User Path."
    }
}

Write-Host "=== Installing Antigravity Unified Configs ===" -ForegroundColor Cyan

# 1. Global Rule (GEMINI.md)
New-Item -ItemType Directory -Force -Path $CfgRoot | Out-Null
New-Item -ItemType Directory -Force -Path $TargetSkillsDir | Out-Null

$SrcGemini = Join-Path $RepoRoot "config\GEMINI.md"
$DstGemini = Join-Path $CfgRoot "GEMINI.md"
if (Test-Path $DstGemini) {
    $BakGemini = "$DstGemini.bak-$Timestamp"
    Copy-Item -Path $DstGemini -Destination $BakGemini -Force
    Write-Host "  [i] Backed up existing GEMINI.md -> $BakGemini"
}
Copy-Item -Path $SrcGemini -Destination $DstGemini -Force
Write-Host "  [+] Installed GEMINI.md -> $DstGemini"

# 2. Global Skills (12 curated skills; preserves unrelated custom skills)
$SrcSkillsRoot = Join-Path $RepoRoot "skills"
$InstalledCount = 0
Get-ChildItem -Path $SrcSkillsRoot -Directory | Sort-Object Name | ForEach-Object {
    $dest = Join-Path $TargetSkillsDir $_.Name
    if (Test-Path $dest) {
        Remove-Item -Path $dest -Recurse -Force
    }
    Copy-Item -Path $_.FullName -Destination $dest -Recurse -Force
    $InstalledCount++
}
Write-Host "  [+] Installed $InstalledCount global skills -> $TargetSkillsDir"

# 3. Optional: Local Token Hygiene Tools (rtk-oss v1.2.1 + uv + serena-agent)
if ($WithTools) {
    Write-Host "`n=== Installing Local Tools (rtk-oss + uv + serena-agent) ===" -ForegroundColor Cyan
    $LocalBin = Join-Path $env:USERPROFILE ".local\bin"
    New-Item -ItemType Directory -Force -Path $LocalBin | Out-Null

    # 3a. rtk-oss v1.2.1 (SHA256 verified, no rtk-proxy, no hooks)
    $RtkVersion = "v1.2.1"
    $RtkZipName = "rtk-oss-x86_64-pc-windows-msvc.zip"
    $RtkBaseUrl = "https://github.com/rtk-ai/rtk/releases/download/$RtkVersion"
    $TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("rtk-install-" + [Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null
    try {
        $ZipPath = Join-Path $TmpDir $RtkZipName
        $ChkPath = Join-Path $TmpDir "checksums.txt"
        Write-Host "  [i] Downloading $RtkZipName ($RtkVersion)..."
        Invoke-WebRequest -Uri "$RtkBaseUrl/$RtkZipName" -OutFile $ZipPath -UseBasicParsing
        Invoke-WebRequest -Uri "$RtkBaseUrl/checksums.txt" -OutFile $ChkPath -UseBasicParsing

        $ExpectedSha = $null
        foreach ($line in (Get-Content -Path $ChkPath)) {
            $parts = ($line.Trim() -split "\s+")
            if ($parts.Count -ge 2 -and $parts[$parts.Count - 1].TrimStart("*") -eq $RtkZipName) {
                $ExpectedSha = $parts[0].ToLowerInvariant()
                break
            }
        }
        if (-not $ExpectedSha) {
            throw "Could not find SHA256 checksum for $RtkZipName in checksums.txt"
        }
        $ActualSha = (Get-FileHash -Path $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($ActualSha -ne $ExpectedSha) {
            throw "SHA256 mismatch for $RtkZipName! Expected $ExpectedSha, got $ActualSha"
        }
        Write-Host "  [+] SHA256 verified: $ActualSha"

        $ExtractDir = Join-Path $TmpDir "extracted"
        Expand-Archive -Path $ZipPath -DestinationPath $ExtractDir -Force
        $RtkExeSrc = Get-ChildItem -Path $ExtractDir -Filter "rtk.exe" -Recurse | Select-Object -First 1
        if (-not $RtkExeSrc) { throw "rtk.exe not found inside $RtkZipName" }
        Copy-Item -Path $RtkExeSrc.FullName -Destination (Join-Path $LocalBin "rtk.exe") -Force
        Write-Host "  [+] Installed rtk-oss -> $(Join-Path $LocalBin 'rtk.exe')"
    } finally {
        if (Test-Path $TmpDir) { Remove-Item -Path $TmpDir -Recurse -Force -ErrorAction SilentlyContinue }
    }

    Add-ToUserPath $LocalBin

    # 3b. uv + serena-agent (no serena-hooks)
    $UvCmd = Get-Command uv -ErrorAction SilentlyContinue
    if (-not $UvCmd) {
        $WingetCmd = Get-Command winget -ErrorAction SilentlyContinue
        if (-not $WingetCmd) {
            throw "uv is not installed and winget was not found. Install uv manually from https://docs.astral.sh/uv/ and re-run."
        }
        Write-Host "  [i] Installing uv via winget..."
        & winget install --id astral-sh.uv -e --accept-source-agreements --accept-package-agreements
        $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User") + ";$LocalBin;$env:LOCALAPPDATA\Microsoft\WinGet\Links"
        $UvCmd = Get-Command uv -ErrorAction SilentlyContinue
    }
    $UvExe = $null
    if ($UvCmd) {
        $UvExe = $UvCmd.Source
    } else {
        foreach ($cand in @((Join-Path $LocalBin "uv.exe"), (Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links\uv.exe"))) {
            if (Test-Path $cand) { $UvExe = $cand; break }
        }
    }
    if (-not $UvExe) { throw "uv.exe could not be located after installation." }

    Write-Host "  [i] Installing serena-agent (Python 3.13) via uv..."
    & $UvExe tool install -p 3.13 serena-agent
    Write-Host "  [+] Installed serena-agent -> $(Join-Path $LocalBin 'serena.exe')"
}

# 4. Optional: Merge Portable MCP Template into ~/.gemini/config/mcp_config.json
if ($WithMcp) {
    Write-Host "`n=== Merging Portable MCP Configuration ===" -ForegroundColor Cyan
    $TplPath = Join-Path $RepoRoot "config\mcp_config.template.json"
    $DstMcp = Join-Path $CfgRoot "mcp_config.json"

    $TplJson = Get-Content -Path $TplPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $ExpandedTpl = Expand-ObjectStrings $TplJson

    if (Test-Path $DstMcp) {
        $BakMcp = "$DstMcp.bak-$Timestamp"
        Copy-Item -Path $DstMcp -Destination $BakMcp -Force
        Write-Host "  [i] Backed up existing mcp_config.json -> $BakMcp"
        $Existing = Get-Content -Path $DstMcp -Raw -Encoding UTF8 | ConvertFrom-Json
    } else {
        $Existing = [PSCustomObject]@{ mcpServers = [PSCustomObject]@{} }
    }

    if (-not $Existing.mcpServers) {
        $Existing | Add-Member -MemberType NoteProperty -Name "mcpServers" -Value ([PSCustomObject]@{}) -Force
    }

    $MergedServers = [ordered]@{}
    foreach ($prop in $Existing.mcpServers.PSObject.Properties) {
        $MergedServers[$prop.Name] = $prop.Value
    }
    foreach ($prop in $ExpandedTpl.mcpServers.PSObject.Properties) {
        $MergedServers[$prop.Name] = $prop.Value
    }
    $Existing.mcpServers = [PSCustomObject]$MergedServers

    $JsonOut = $Existing | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($DstMcp, $JsonOut + "`n", (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "  [+] Merged MCP servers -> $DstMcp"
}

# 5. Optional: Copy Project-Only Skills into <ProjectDir>\.agents\skills\
if ($ProjectDir) {
    if (-not (Test-Path $ProjectDir)) {
        throw "ProjectDir does not exist: $ProjectDir"
    }
    $ProjSrcRoot = Join-Path $RepoRoot "project-skills"
    $ProjTarget = Join-Path $ProjectDir ".agents\skills"
    New-Item -ItemType Directory -Force -Path $ProjTarget | Out-Null

    $Available = Get-ChildItem -Path $ProjSrcRoot -Directory | Select-Object -ExpandProperty Name
    $Selected = @()
    if ($ProjectSkills -and $ProjectSkills.Count -gt 0) {
        foreach ($entry in $ProjectSkills) {
            foreach ($part in ($entry -split ",")) {
                $name = $part.Trim()
                if ($name) { $Selected += $name }
            }
        }
    } else {
        $Selected = $Available
    }

    $CopiedProj = 0
    foreach ($name in $Selected) {
        $src = Join-Path $ProjSrcRoot $name
        if (-not (Test-Path $src)) {
            Write-Warning "Project skill not found: $name (available: $($Available -join ', '))"
            continue
        }
        $dst = Join-Path $ProjTarget $name
        if (Test-Path $dst) { Remove-Item -Path $dst -Recurse -Force }
        Copy-Item -Path $src -Destination $dst -Recurse -Force
        $CopiedProj++
    }
    Write-Host "`n  [+] Copied $CopiedProj project skill(s) -> $ProjTarget"
}

Write-Host "`nDone! Restart or start a new Antigravity conversation for changes to take effect." -ForegroundColor Green
