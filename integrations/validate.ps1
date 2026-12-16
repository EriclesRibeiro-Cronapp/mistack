<#
.SYNOPSIS
Validates the mistack repository invariants.

.DESCRIPTION
Checks canonical skill frontmatter, generated Claude Code and Cursor pointers,
relative references and Markdown links, and the README skill table. Reports
formatting warnings. Exits with code 1 when any error is found.

.EXAMPLE
powershell -NoProfile -ExecutionPolicy Bypass -File integrations/validate.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$SkillsRoot = Join-Path $RepoRoot 'skills'

$script:errors = New-Object System.Collections.Generic.List[string]
$script:warnings = New-Object System.Collections.Generic.List[string]

function Add-ValidationError {
    param([string]$Message)
    $script:errors.Add($Message)
}

function Add-ValidationWarning {
    param([string]$Message)
    $script:warnings.Add($Message)
}

function Get-RepoRelativePath {
    param([string]$Path)
    $full = [System.IO.Path]::GetFullPath($Path)
    $root = $RepoRoot.TrimEnd([char[]]@('\', '/'))
    if ($full.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $full.Substring($root.Length).TrimStart([char[]]@('\', '/')).Replace('\', '/')
    }
    return $full.Replace('\', '/')
}

function Get-FieldLine {
    param([string]$Content, [string]$Field)
    $pattern = '(?m)^' + [regex]::Escape($Field) + ':[ \t]*(.+?)[ \t]*\r?$'
    $match = [regex]::Match($Content, $pattern)
    if ($match.Success) {
        return $match.Groups[1].Value.Trim()
    }
    return $null
}

function Read-SkillMetadata {
    param([string]$DirPath)
    $id = Split-Path -Leaf $DirPath
    $file = Join-Path $DirPath 'SKILL.md'
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Add-ValidationError "[metadata] skills/${id}: missing SKILL.md"
        return $null
    }
    $lines = [System.IO.File]::ReadAllLines($file)
    $rel = Get-RepoRelativePath $file
    if ($lines.Count -lt 2 -or $lines[0].Trim() -ne '---') {
        Add-ValidationError "[metadata] ${rel}: missing opening frontmatter delimiter"
        return $null
    }
    $closeIndex = -1
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq '---') {
            $closeIndex = $i
            break
        }
    }
    if ($closeIndex -lt 0) {
        Add-ValidationError "[metadata] ${rel}: missing closing frontmatter delimiter"
        return $null
    }
    $name = $null
    $description = $null
    for ($i = 1; $i -lt $closeIndex; $i++) {
        if ($lines[$i] -match '^name:\s*(.+?)\s*$') {
            $name = $Matches[1].Trim()
        } elseif ($lines[$i] -match '^description:\s*(.+?)\s*$') {
            $description = $Matches[1].Trim()
        }
    }
    $ok = $true
    if ([string]::IsNullOrWhiteSpace($name)) {
        Add-ValidationError "[metadata] skills/$id/SKILL.md: missing name"
        $ok = $false
    }
    if ([string]::IsNullOrWhiteSpace($description)) {
        Add-ValidationError "[metadata] skills/$id/SKILL.md: missing description"
        $ok = $false
    } elseif (-not ($description.Length -ge 2 -and $description.StartsWith("'") -and $description.EndsWith("'"))) {
        Add-ValidationError "[metadata] skills/$id/SKILL.md: description must be single-quoted"
        $ok = $false
    }
    if (-not [string]::IsNullOrWhiteSpace($name) -and $name -ne $id) {
        Add-ValidationError "[metadata] skills/$id/SKILL.md: name '$name' does not match directory id '$id'"
        $ok = $false
    }
    if (-not $ok) {
        return $null
    }
    return [pscustomobject]@{
        Id = $id
        Name = $name
        Description = $description
        Dir = $DirPath
        File = $file
    }
}

function Test-SkillAdapters {
    param($Meta)
    $id = $Meta.Id
    $marker = "<!-- mistack-adapter: generated from skills/$id/SKILL.md; edit the canonical source -->"

    $claudePath = Join-Path $RepoRoot ".claude/skills/$id/SKILL.md"
    if (-not (Test-Path -LiteralPath $claudePath -PathType Leaf)) {
        Add-ValidationError "[adapters] missing Claude adapter: .claude/skills/$id/SKILL.md"
    } else {
        $rel = Get-RepoRelativePath $claudePath
        $content = [System.IO.File]::ReadAllText($claudePath)
        if (-not $content.Contains($marker)) {
            Add-ValidationError "[adapters] ${rel}: missing generated adapter marker"
        }
        if ((Get-FieldLine $content 'name') -ne $Meta.Name) {
            Add-ValidationError "[adapters] ${rel}: name mismatch with canonical skill"
        }
        if ((Get-FieldLine $content 'description') -ne $Meta.Description) {
            Add-ValidationError "[adapters] ${rel}: description mismatch with canonical skill (run SyncPointers)"
        }
        $claudeLink = '](../../../skills/' + $id + '/SKILL.md)'
        if (-not $content.Contains($claudeLink)) {
            Add-ValidationError "[adapters] ${rel}: pointer to canonical SKILL.md is missing"
        }
    }

    $cursorPath = Join-Path $RepoRoot ".cursor/rules/$id.mdc"
    if (-not (Test-Path -LiteralPath $cursorPath -PathType Leaf)) {
        Add-ValidationError "[adapters] missing Cursor rule: .cursor/rules/$id.mdc"
    } else {
        $rel = Get-RepoRelativePath $cursorPath
        $content = [System.IO.File]::ReadAllText($cursorPath)
        if (-not $content.Contains($marker)) {
            Add-ValidationError "[adapters] ${rel}: missing generated adapter marker"
        }
        if ((Get-FieldLine $content 'description') -ne $Meta.Description) {
            Add-ValidationError "[adapters] ${rel}: description mismatch with canonical skill (run sync)"
        }
        $cursorLink = '](../../skills/' + $id + '/SKILL.md)'
        if (-not $content.Contains($cursorLink)) {
            Add-ValidationError "[adapters] ${rel}: pointer to canonical SKILL.md is missing"
        }
    }
}

function Test-AdapterSets {
    param($SkillIds)
    $claudeRoot = Join-Path $RepoRoot '.claude/skills'
    if (-not (Test-Path -LiteralPath $claudeRoot -PathType Container)) {
        Add-ValidationError "[adapters] missing directory: .claude/skills"
    } else {
        foreach ($entry in Get-ChildItem -LiteralPath $claudeRoot -Force) {
            if (-not $entry.PSIsContainer -or -not $SkillIds.Contains($entry.Name)) {
                Add-ValidationError "[adapters] unexpected entry in .claude/skills: $(Get-RepoRelativePath $entry.FullName)"
            }
        }
    }
    $cursorRoot = Join-Path $RepoRoot '.cursor/rules'
    if (-not (Test-Path -LiteralPath $cursorRoot -PathType Container)) {
        Add-ValidationError "[adapters] missing directory: .cursor/rules"
    } else {
        foreach ($entry in Get-ChildItem -LiteralPath $cursorRoot -Force) {
            if ($entry.PSIsContainer -or $entry.Extension -ne '.mdc' -or -not $SkillIds.Contains($entry.BaseName)) {
                Add-ValidationError "[adapters] unexpected entry in .cursor/rules: $(Get-RepoRelativePath $entry.FullName)"
            }
        }
    }
}

function Test-SkillReferences {
    param($Meta)
    $content = [System.IO.File]::ReadAllText($Meta.File)
    $refs = New-Object System.Collections.Generic.List[string]
    foreach ($pattern in @('`(references/[A-Za-z0-9._-]+\.md)`', '`(\.\./[A-Za-z0-9._-]+/SKILL\.md)`')) {
        foreach ($match in [regex]::Matches($content, $pattern)) {
            $ref = $match.Groups[1].Value
            if (-not $refs.Contains($ref)) {
                $refs.Add($ref)
            }
        }
    }
    foreach ($ref in $refs) {
        $candidate = Join-Path $Meta.Dir $ref
        if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            Add-ValidationError "[refs] $(Get-RepoRelativePath $Meta.File) references missing file: $ref"
        }
    }
}

function Test-MarkdownLinks {
    $files = New-Object System.Collections.Generic.List[string]
    foreach ($path in @((Join-Path $RepoRoot 'README.md'), (Join-Path $RepoRoot 'integrations/README.md'))) {
        if (Test-Path -LiteralPath $path -PathType Leaf) {
            $files.Add($path)
        }
    }
    if (Test-Path -LiteralPath $SkillsRoot -PathType Container) {
        foreach ($file in Get-ChildItem -LiteralPath $SkillsRoot -Recurse -File -Filter '*.md') {
            $files.Add($file.FullName)
        }
    }
    foreach ($file in $files) {
        $inFence = $false
        $lineNumber = 0
        foreach ($line in [System.IO.File]::ReadLines($file)) {
            $lineNumber++
            if ($line -match '^```') {
                $inFence = -not $inFence
                continue
            }
            if ($inFence) {
                continue
            }
            foreach ($match in [regex]::Matches($line, '\]\(([^)]+)\)')) {
                $target = $match.Groups[1].Value.Trim()
                if ($target.StartsWith('<') -and $target.EndsWith('>')) {
                    $target = $target.Substring(1, $target.Length - 2)
                }
                if ($target -match '^(\S+)\s+"[^"]*"$') {
                    $target = $Matches[1]
                }
                if ($target -match '^(https?://|mailto:|#)') {
                    continue
                }
                $target = ($target -split '#', 2)[0]
                $target = ($target -split '\?', 2)[0]
                if ([string]::IsNullOrWhiteSpace($target)) {
                    continue
                }
                $base = Split-Path -Parent $file
                $resolved = Join-Path $base $target
                if (-not (Test-Path -LiteralPath $resolved)) {
                    Add-ValidationError "[links] $(Get-RepoRelativePath $file):${lineNumber}: broken link: $target"
                }
            }
        }
    }
}

function Test-ReadmeSkillTable {
    param($SkillIds)
    $readmePath = Join-Path $RepoRoot 'README.md'
    if (-not (Test-Path -LiteralPath $readmePath -PathType Leaf)) {
        Add-ValidationError "[readme] missing README.md"
        return
    }
    $inSection = $false
    $tableIds = New-Object System.Collections.Generic.List[string]
    foreach ($line in [System.IO.File]::ReadLines($readmePath)) {
        if ($line -match '^##\s+Skills\s*$') {
            $inSection = $true
            continue
        }
        if ($inSection -and $line -match '^##\s+') {
            break
        }
        if ($inSection -and $line.TrimStart().StartsWith('|')) {
            foreach ($match in [regex]::Matches($line, 'skills/([A-Za-z0-9._-]+)/SKILL\.md')) {
                $tableId = $match.Groups[1].Value
                if (-not $tableIds.Contains($tableId)) {
                    $tableIds.Add($tableId)
                }
            }
        }
    }
    foreach ($id in $SkillIds) {
        if (-not $tableIds.Contains($id)) {
            Add-ValidationError "[readme] README.md Skills table is missing skill: $id"
        }
    }
    foreach ($id in $tableIds) {
        if (-not $SkillIds.Contains($id)) {
            Add-ValidationError "[readme] README.md Skills table references unknown skill: $id"
        }
    }
}

function Test-Formatting {
    $files = New-Object System.Collections.Generic.List[string]
    foreach ($path in @((Join-Path $RepoRoot 'README.md'), (Join-Path $RepoRoot 'integrations/README.md'))) {
        if (Test-Path -LiteralPath $path -PathType Leaf) {
            $files.Add($path)
        }
    }
    if (Test-Path -LiteralPath $SkillsRoot -PathType Container) {
        foreach ($file in Get-ChildItem -LiteralPath $SkillsRoot -Recurse -File -Filter '*.md') {
            $files.Add($file.FullName)
        }
    }
    foreach ($file in $files) {
        $rel = Get-RepoRelativePath $file
        $bytes = [System.IO.File]::ReadAllBytes($file)
        if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
            Add-ValidationWarning "[format] ${rel}: UTF-8 BOM present"
        }
        $text = [System.IO.File]::ReadAllText($file)
        if ([regex]::IsMatch($text, '(?m)[ \t]+\r?$')) {
            Add-ValidationWarning "[format] ${rel}: trailing whitespace"
        }
        if ($text.Length -gt 0 -and -not $text.EndsWith("`n")) {
            Add-ValidationWarning "[format] ${rel}: missing final newline"
        }
        $fences = ([regex]::Matches($text, '(?m)^```')).Count
        if (($fences % 2) -ne 0) {
            Add-ValidationWarning "[format] ${rel}: unbalanced code fences"
        }
    }
}

Write-Host "Validating mistack at $RepoRoot"
$skillIds = New-Object System.Collections.Generic.List[string]
$skillCount = 0

if (-not (Test-Path -LiteralPath $SkillsRoot -PathType Container)) {
    Add-ValidationError "[metadata] missing skills directory: skills/"
} else {
    $skillDirs = @(Get-ChildItem -LiteralPath $SkillsRoot -Directory | Sort-Object Name)
    if ($skillDirs.Count -eq 0) {
        Add-ValidationError "[metadata] no skills found in skills/"
    }
    foreach ($dir in $skillDirs) {
        $skillCount++
        $skillIds.Add($dir.Name)
        $meta = Read-SkillMetadata -DirPath $dir.FullName
        if (-not $meta) {
            continue
        }
        Test-SkillAdapters -Meta $meta
        Test-SkillReferences -Meta $meta
    }
    Test-AdapterSets -SkillIds $skillIds
    Test-ReadmeSkillTable -SkillIds $skillIds
    Test-MarkdownLinks
    Test-Formatting
}

if ($script:errors.Count -gt 0) {
    foreach ($message in $script:errors) {
        Write-Host "error: $message"
    }
}
foreach ($message in $script:warnings) {
    Write-Host "warning: $message"
}
if ($script:errors.Count -gt 0) {
    Write-Host "FAILED: $($script:errors.Count) error(s), $($script:warnings.Count) warning(s)"
    exit 1
}
Write-Host "OK: mistack validation passed ($skillCount skills checked, $($script:warnings.Count) warning(s))."
exit 0
