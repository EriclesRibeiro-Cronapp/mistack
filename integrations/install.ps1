<#
.SYNOPSIS
Installs mistack adapters for Claude Code and Cursor, or synchronizes the
checked-in project adapters.

.DESCRIPTION
The canonical skill content lives in skills/. This script never copies skill
content. It creates Claude Code junctions (or symlinks) to the canonical skill
directories, generates thin Cursor rule pointers for another project, or
regenerates the checked-in .claude/skills and .cursor/rules pointers with
relative paths.

.PARAMETER Target
claude: create junctions/symlinks in ClaudeSkillsPath.
cursor: generate .mdc pointers in ProjectPath/.cursor/rules.
all: run both.

.PARAMETER ProjectPath
Project that receives Cursor rules when -Target cursor is used.

.PARAMETER ClaudeSkillsPath
Claude Code personal skills directory. Defaults to ~/.claude/skills.

.PARAMETER SyncPointers
Regenerate the repository's checked-in .claude/skills and .cursor/rules
pointers. Use this after changing canonical name or description fields.

.PARAMETER Force
Replace existing generated files, or an existing non-generated pointer file.
Real directories in the Claude skills path are never removed.

.PARAMETER DryRun
Print actions without writing files or creating links.

.EXAMPLE
pwsh integrations/install.ps1 -SyncPointers

.EXAMPLE
pwsh integrations/install.ps1 -Target claude -DryRun

.EXAMPLE
pwsh integrations/install.ps1 -Target cursor -ProjectPath C:\work\my-project
#>
[CmdletBinding(DefaultParameterSetName = 'Install')]
param(
    [Parameter(ParameterSetName = 'Install', Mandatory = $true)]
    [ValidateSet('claude', 'cursor', 'all')]
    [string]$Target,

    [Parameter(ParameterSetName = 'Install')]
    [string]$ProjectPath = (Get-Location).Path,

    [Parameter(ParameterSetName = 'Install')]
    [string]$ClaudeSkillsPath = (Join-Path $HOME '.claude\skills'),

    [Parameter(ParameterSetName = 'Sync', Mandatory = $true)]
    [switch]$SyncPointers,

    [switch]$Force,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$SkillsRoot = Join-Path $RepoRoot 'skills'
if (-not (Test-Path -LiteralPath $SkillsRoot)) {
    throw "Skills root not found: $SkillsRoot"
}

function ConvertFrom-YamlScalar {
    param([string]$Value)
    $v = $Value.Trim()
    if ($v.Length -ge 2) {
        if ($v.StartsWith("'") -and $v.EndsWith("'")) {
            return $v.Substring(1, $v.Length - 2).Replace("''", "'")
        }
        if ($v.StartsWith('"') -and $v.EndsWith('"')) {
            return $v.Substring(1, $v.Length - 2)
        }
    }
    return $v
}

function ConvertTo-YamlSingleQuoted {
    param([string]$Value)
    return "'" + $Value.Replace("'", "''") + "'"
}

function Get-SkillMetadata {
    param([string]$Path)
    $file = Join-Path $Path 'SKILL.md'
    if (-not (Test-Path -LiteralPath $file)) {
        return $null
    }
    $content = Get-Content -Raw -LiteralPath $file
    $nameMatch = [regex]::Match($content, '(?m)^name:[ \t]*(.+?)[ \t]*\r?$')
    $descMatch = [regex]::Match($content, '(?m)^description:[ \t]*(.+?)[ \t]*\r?$')
    if (-not $nameMatch.Success -or -not $descMatch.Success) {
        throw "Missing name or description in $file"
    }
    return [pscustomobject]@{
        Id          = Split-Path -Leaf $Path
        Name        = ConvertFrom-YamlScalar $nameMatch.Groups[1].Value
        Description = ConvertFrom-YamlScalar $descMatch.Groups[1].Value
        Path        = (Resolve-Path -LiteralPath $Path).Path
        File        = (Resolve-Path -LiteralPath $file).Path
    }
}

function Write-TextFile {
    param(
        [string]$Path,
        [string]$Content,
        [switch]$DryRun
    )
    if ($DryRun) {
        Write-Host "[dry-run] write $Path"
        return
    }
    $parent = Split-Path -Parent $Path
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    $encoding = New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false
    [System.IO.File]::WriteAllText($Path, $Content + "`n", $encoding)
}

function Test-GeneratedPointer {
    param([string]$Path, [string]$Marker)
    if (-not (Test-Path -LiteralPath $Path)) {
        return $false
    }
    $text = Get-Content -Raw -LiteralPath $Path
    return $text.Contains($Marker)
}

function Write-PointerFile {
    param(
        [string]$Path,
        [string]$Content,
        [string]$Marker,
        [switch]$Force,
        [switch]$DryRun
    )
    if ((Test-Path -LiteralPath $Path) -and -not $Force) {
        if (-not (Test-GeneratedPointer -Path $Path -Marker $Marker)) {
            Write-Warning "Skipping existing non-generated file: $Path (use -Force to replace)"
            return
        }
    }
    Write-TextFile -Path $Path -Content $Content -DryRun:$DryRun
}

function Test-SkillLink {
    param([string]$Destination, [string]$Source)
    if (-not (Test-Path -LiteralPath $Destination)) {
        return $false
    }
    $item = Get-Item -LiteralPath $Destination -Force
    if (-not ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
        return $false
    }
    $sourceFull = [System.IO.Path]::GetFullPath($Source).TrimEnd(
        [char[]]@([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
    )
    foreach ($target in @($item.Target)) {
        if (-not $target) {
            continue
        }
        try {
            $targetFull = [System.IO.Path]::GetFullPath($target).TrimEnd(
                [char[]]@([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
            )
            if ($targetFull -eq $sourceFull) {
                return $true
            }
        } catch {
            continue
        }
    }
    return $false
}

function New-SkillLink {
    param(
        [string]$Destination,
        [string]$Source,
        [switch]$DryRun
    )
    if ($DryRun) {
        Write-Host "[dry-run] link $Destination -> $Source"
        return
    }
    $parent = Split-Path -Parent $Destination
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    if ($env:OS -eq 'Windows_NT') {
        New-Item -ItemType Junction -Path $Destination -Target $Source | Out-Null
    } else {
        New-Item -ItemType SymbolicLink -Path $Destination -Target $Source | Out-Null
    }
}

function Install-Claude {
    Write-Host "Claude skills directory: $ClaudeSkillsPath"
    if (-not $DryRun -and -not (Test-Path -LiteralPath $ClaudeSkillsPath)) {
        New-Item -ItemType Directory -Path $ClaudeSkillsPath -Force | Out-Null
    }
    foreach ($skill in $allSkills) {
        $destination = Join-Path $ClaudeSkillsPath $skill.Id
        if (Test-Path -LiteralPath $destination) {
            if (Test-SkillLink -Destination $destination -Source $skill.Path) {
                Write-Host "ok   $($skill.Id)"
            } else {
                Write-Warning "skip $($skill.Id): destination exists and is not a junction to the canonical skill"
            }
            continue
        }
        New-SkillLink -Destination $destination -Source $skill.Path -DryRun:$DryRun
        if (-not $DryRun) {
            Write-Host "link $($skill.Id)"
        }
    }
}

function Install-Cursor {
    if (-not (Test-Path -LiteralPath $ProjectPath)) {
        throw "Project path not found: $ProjectPath"
    }
    $projectFull = (Resolve-Path -LiteralPath $ProjectPath).Path.TrimEnd(
        [char[]]@([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
    )
    $repoFull = $RepoRoot.TrimEnd(
        [char[]]@([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
    )
    if ($projectFull -eq $repoFull) {
        Write-Warning "ProjectPath is the mistack repository; use -SyncPointers to keep relative adapters."
        return
    }
    $rulesPath = Join-Path $ProjectPath '.cursor\rules'
    Write-Host "Cursor rules directory: $rulesPath"
    if (-not $DryRun -and -not (Test-Path -LiteralPath $rulesPath)) {
        New-Item -ItemType Directory -Path $rulesPath -Force | Out-Null
    }
    foreach ($skill in $allSkills) {
        $destination = Join-Path $rulesPath ($skill.Id + '.mdc')
        $marker = "<!-- mistack-adapter: generated from skills/$($skill.Id)/SKILL.md; edit the canonical source -->"
        $description = ConvertTo-YamlSingleQuoted $skill.Description
        $content = @"
---
description: $description
alwaysApply: false
---

# $($skill.Name) - adapter

$marker

This rule is a pointer, not the canonical skill. Read and follow:

``$($skill.File)``

The canonical file is the source of truth. Do not duplicate or paraphrase it.
"@
        Write-PointerFile -Path $destination -Content $content -Marker $marker -Force:$Force -DryRun:$DryRun
    }
}

function Sync-ProjectPointers {
    $claudeRoot = Join-Path $RepoRoot '.claude\skills'
    $cursorRoot = Join-Path $RepoRoot '.cursor\rules'
    foreach ($skill in $allSkills) {
        $marker = "<!-- mistack-adapter: generated from skills/$($skill.Id)/SKILL.md; edit the canonical source -->"
        $description = ConvertTo-YamlSingleQuoted $skill.Description

        $claudeDestination = Join-Path $claudeRoot (Join-Path $skill.Id 'SKILL.md')
        $claudeContent = @"
---
name: $($skill.Name)
description: $description
---

# $($skill.Name) - adapter

$marker

This file is a pointer, not the canonical skill. Read and follow:

[``skills/$($skill.Id)/SKILL.md``](../../../skills/$($skill.Id)/SKILL.md)

The path is relative to this file and to the repository root: ``skills/$($skill.Id)/SKILL.md``. Do not duplicate or paraphrase the canonical content.
"@
        Write-PointerFile -Path $claudeDestination -Content $claudeContent -Marker $marker -Force:$Force -DryRun:$DryRun

        $cursorDestination = Join-Path $cursorRoot ($skill.Id + '.mdc')
        $cursorContent = @"
---
description: $description
alwaysApply: false
---

# $($skill.Name) - adapter

$marker

This rule is a pointer, not the canonical skill. Read and follow:

[``skills/$($skill.Id)/SKILL.md``](../../skills/$($skill.Id)/SKILL.md)

The path is relative to this rule and to the repository root: ``skills/$($skill.Id)/SKILL.md``. Do not duplicate or paraphrase the canonical content.
"@
        Write-PointerFile -Path $cursorDestination -Content $cursorContent -Marker $marker -Force:$Force -DryRun:$DryRun
    }
}

$allSkills = @(
    Get-ChildItem -LiteralPath $SkillsRoot -Directory |
        Sort-Object Name |
        ForEach-Object {
            $meta = Get-SkillMetadata -Path $_.FullName
            if ($meta) {
                $meta
            }
        }
)
if ($allSkills.Count -eq 0) {
    throw "No skills found in $SkillsRoot"
}

if ($PSCmdlet.ParameterSetName -eq 'Sync') {
    Sync-ProjectPointers
    return
}

switch ($Target) {
    'claude' {
        Install-Claude
    }
    'cursor' {
        Install-Cursor
    }
    'all' {
        Install-Claude
        Install-Cursor
    }
}
