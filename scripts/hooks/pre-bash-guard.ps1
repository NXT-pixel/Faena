#Requires -Version 5.1
<#
.SYNOPSIS
    PreToolUse hook (Bash) para Claude Code: bloquea commits/pushes en Proyecto/ sin identidad Git corporativa local.
#>
$ErrorActionPreference = 'Stop'

try {
    $rawInput = [Console]::In.ReadToEnd()
    if (-not $rawInput -or -not $rawInput.Trim()) { exit 0 }
    $payload = $rawInput | ConvertFrom-Json
}
catch {
    exit 0
}

$command = $null
if ($payload.tool_input -and $payload.tool_input.command) {
    $command = [string] $payload.tool_input.command
}
if (-not $command) { exit 0 }

# Solo inspecciona comandos git commit o git push
if ($command -notmatch '(?i)\bgit\b.*\b(commit|push)\b') {
    exit 0
}

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

# Intentar resolver el repo destino desde -C <ruta>, cd <ruta> o el PWD actual
$targetPath = $null
if ($command -match '(?i)(?:-C|cd\s+(?:/d\s+)?)\s*["'']?([^"''\s;&|]+)["'']?') {
    $candidate = $Matches[1]
    if ([System.IO.Path]::IsPathRooted($candidate)) {
        $targetPath = $candidate
    }
    else {
        $targetPath = Join-Path $repoRoot $candidate
    }
}
else {
    $targetPath = (Get-Location).Path
}

if (-not $targetPath -or -not (Test-Path -LiteralPath $targetPath)) {
    exit 0
}

$normalized = ($targetPath -replace '\\', '/')
$normalizedRoot = ($repoRoot -replace '\\', '/')
$rel = if ($normalized.StartsWith($normalizedRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
    $normalized.Substring($normalizedRoot.Length).TrimStart('/')
}
else {
    $normalized
}

# Solo aplica a repositorios de cliente dentro de Proyecto/ o tenants/<tenant>/Proyecto/
if ($rel -notmatch '^(?:tenants/[^/]+/)?Proyecto/[^/]+') {
    exit 0
}

$localEmail = (& git -C $targetPath config --local user.email 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $localEmail -or -not $localEmail.Trim()) {
    [Console]::Error.WriteLine("FAENA GUARD (PROTOCOL.md §2.5): '$rel' no tiene 'git config --local user.email' configurado. Consulta team-context.md y configuralo localmente antes de hacer commit/push.")
    exit 2
}

$email = $localEmail.Trim()
if ($email -match '(?i)@(gmail|hotmail|outlook|live|yahoo|icloud|protonmail)\.') {
    [Console]::Error.WriteLine("FAENA GUARD (PROTOCOL.md §2.5): el email local '$email' en '$rel' parece personal. Configura la identidad corporativa de team-context.md con 'git -C <repo> config --local user.email'.")
    exit 2
}

exit 0
