<#
.SYNOPSIS
  The checks a CI would run, for a repository that cannot have one.

.DESCRIPTION
  Every behaviour test needs the game, so this covers what can be checked here: skill copies,
  versions, the address table, the fixes index, the shipped ini, the hand-assembled scripts, the
  shared loader, and what must not be in tracked files. With -Game it also checks the translated
  texts against that install's talk tables. With -Build it also runs build.bat.

  Exits 1 if anything fails.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\check-repo.ps1 -Game "<game>"
#>
param(
    [string]$Game = $env:WITCHER_DIR,
    [switch]$Build
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $root
$failures = 0

function Report([string]$name, [string[]]$problems) {
    if ($problems.Count -eq 0) {
        Write-Output "ok    $name"
        return
    }
    $script:failures++
    Write-Output "FAIL  $name"
    $problems | ForEach-Object { Write-Output "      $_" }
}

# Skill copies
$sync = @(& powershell -NoProfile -ExecutionPolicy Bypass -File tools\sync-agent-skills.ps1 -Check)
Report 'skills in sync' $(if ($LASTEXITCODE -ne 0) { $sync } else { @() })

# Versions
$changelog = (Select-String -Path CHANGELOG.md -Pattern '^## (\d+\.\d+\.\d+)' |
    Select-Object -First 1).Matches[0].Groups[1].Value
$source = Get-Content src\enginefix.c -Raw
$versionProblems = @()
if ($source -notmatch "#define ENGINEFIX_VERSION\s+`"$([regex]::Escape($changelog))`"") {
    $versionProblems += "ENGINEFIX_VERSION in src\enginefix.c differs from CHANGELOG.md ($changelog)"
}
Report 'versions match' $versionProblems

# Address table
$addresses = @(& python -I tools/address-table.py --check 2>&1 | ForEach-Object { "$_" })
Report 'address table' $(if ($LASTEXITCODE -ne 0) { $addresses } else { @() })

# Fixes index
$index = Get-Content docs\fixes\README.md -Raw
$unlisted = @(Get-ChildItem docs\fixes -Filter *.md |
    Where-Object { $_.Name -ne 'README.md' -and $index -notmatch [regex]::Escape("($($_.Name))") } |
    ForEach-Object { "docs/fixes/$($_.Name) is not listed in docs/fixes/README.md" })
Report 'fixes index' $unlisted

# Shipped ini: every switch the DLL reads outside [debug] is in it
$ini = Get-Content mod\System\witcher_enginefix.ini
$section = ''
$keys = @{}
foreach ($line in $ini) {
    if ($line -match '^\s*\[([a-z]+)\]') { $section = $Matches[1]; continue }
    if ($line -match '^\s*([a-z0-9_]+)\s*=') { $keys["$section.$($Matches[1])"] = $true }
}
$wanted = @()
$wanted += [regex]::Matches($source, 'FixEnabled\("([a-z0-9_]+)"\)') | ForEach-Object { "fixes.$($_.Groups[1].Value)" }
$wanted += [regex]::Matches($source, 'Ini(?:Flag|Int)\("(fixes|qol|graphics)",\s*"([a-z0-9_]+)"') |
    ForEach-Object { "$($_.Groups[1].Value).$($_.Groups[2].Value)" }
$missing = @($wanted | Sort-Object -Unique | Where-Object { -not $keys.ContainsKey($_) } |
    ForEach-Object { "[$($_.Split('.')[0])] $($_.Split('.')[1]) is read by the DLL but not in mod/System/witcher_enginefix.ini" })
Report 'shipped ini has every switch' $missing

# Hand-assembled NWScript
$ncs = @(& python -I tools/build_ef_ncs.py --check 2>&1 | ForEach-Object { "$_" })
Report 'ef_*.ncs match tools/build_ef_ncs.py' $(if ($LASTEXITCODE -ne 0) { $ncs } else { @() })

# Shared loader, byte-identical in every mod that ships it (siblings checked when present)
$loader = 'mod\System\Scripts\testtools.lua'
$loaderProblems = @()
$checked = 0
foreach ($sibling in @('witcher-speed-toggle', 'witcher-quick-loot')) {
    $other = Join-Path (Split-Path -Parent $root) "$sibling\$loader"
    if (-not (Test-Path -LiteralPath $other)) { continue }
    $checked++
    if ((Get-FileHash -LiteralPath $loader).Hash -ne (Get-FileHash -LiteralPath $other).Hash) {
        $loaderProblems += "$loader differs from ..\$sibling\$loader"
    }
}
if ((Get-Content $loader -Raw) -notmatch "'enginefix_hook'|`"enginefix_hook`"") {
    $loaderProblems += "$loader does not list enginefix_hook"
}
Report "shared loader ($checked sibling(s) found)" $loaderProblems

# Tracked files
$tracked = @(& git ls-files)
$forbidden = @($tracked | Where-Object {
    $_ -match '^docs/(plans|local)/' -or $_ -match '\.(exe|dll|pdb|obj|dmp|csv|log|luc|bif|tlk|TheWitcherSave)$'
} | ForEach-Object { "$_ should not be tracked" })
Report 'nothing forbidden tracked' $forbidden

# Machine paths and pointers to personal notes. AGENTS.md and the conventions describe these
# folders, and the skills use them.
$allowed = '^(AGENTS\.md|docs/conventions\.md|\.gitignore|\.agents/|\.claude/|tools/check-repo\.ps1)'
$patterns = @(
    'C:[\\/]Users[\\/]',
    'SteamLibrary',
    'userdata[\\/][0-9]{7,}',
    '7656119[0-9]{10}',
    'docs/plans/',
    'docs/local/'
)
$leaks = @()
foreach ($pattern in $patterns) {
    $hits = @(& git grep -n -I -E -e $pattern 2>$null)
    $leaks += @($hits | Where-Object { ($_ -split ':')[0] -notmatch $allowed })
}
Report 'no machine paths or note pointers' @($leaks | ForEach-Object { $_.Substring(0, [Math]::Min(110, $_.Length)) })

# Translations against the game's talk tables
if ($Game) {
    $texts = @(& python -I tools/check_texts.py $Game 2>&1 | ForEach-Object { "$_" })
    Report 'texts fit the game fonts' $(if ($LASTEXITCODE -ne 0) { $texts } else { @() })
}
else {
    Write-Output 'skip  texts (no -Game and no WITCHER_DIR)'
}

# Build
if ($Build) {
    $out = @(& cmd /c "`"$root\build.bat`"" 2>&1 | ForEach-Object { "$_" })
    Report 'build.bat' $(if ($LASTEXITCODE -ne 0) { $out | Select-Object -Last 15 } else { @() })
}
else {
    Write-Output 'skip  build (no -Build)'
}

if ($failures -gt 0) {
    Write-Output "$failures check(s) failed"
    exit 1
}
Write-Output 'all checks passed'
exit 0
