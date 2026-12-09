#Requires -Version 5.1
<#
.SYNOPSIS
    Pre-shell guard compartido:
      - Claude Code / Codex: PreToolUse (Bash) via tool_input.command
      - Cursor: beforeShellExecution via command (+ hook_event_name)

    Bloquea commits/pushes en Proyecto/ sin identidad Git corporativa local.
#>
$ErrorActionPreference = 'Stop'

function Write-CursorPermission {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('allow', 'deny', 'ask')]
        [string] $Permission,
        [string] $Message = ''
    )

    if ($Message) {
        $escaped = $Message.
            Replace('\', '\\').
            Replace('"', '\"').
            Replace("`r", '').
            Replace("`n", '\n')
        Write-Output "{`"permission`":`"$Permission`",`"user_message`":`"$escaped`",`"agent_message`":`"$escaped`"}"
    }
    else {
        Write-Output "{`"permission`":`"$Permission`"}"
    }
}

function Exit-Allow {
    param([bool] $IsCursor)
    if ($IsCursor) { Write-CursorPermission -Permission allow }
    exit 0
}

function Exit-Deny {
    param(
        [bool] $IsCursor,
        [Parameter(Mandatory = $true)]
        [string] $Message
    )
    if ($IsCursor) {
        Write-CursorPermission -Permission deny -Message $Message
        exit 0
    }
    [Console]::Error.WriteLine($Message)
    exit 2
}

try {
    $rawInput = [Console]::In.ReadToEnd()
    if (-not $rawInput -or -not $rawInput.Trim()) { exit 0 }
    $payload = $rawInput | ConvertFrom-Json
}
catch {
    exit 0
}

$isCursor = ($payload.PSObject.Properties.Name -contains 'hook_event_name') -or
    (($payload.PSObject.Properties.Name -contains 'command') -and -not $payload.tool_input)

$command = $null
if ($payload.tool_input -and $payload.tool_input.command) {
    $command = [string] $payload.tool_input.command
}
elseif ($payload.command) {
    $command = [string] $payload.command
}
if (-not $command) { Exit-Allow -IsCursor $isCursor }

# Solo inspecciona comandos git commit o git push
if ($command -notmatch '(?i)\bgit\b.*\b(commit|push)\b') {
    Exit-Allow -IsCursor $isCursor
}

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

# Intentar resolver el repo destino desde -C <ruta>, cd <ruta>, cwd del payload o el PWD actual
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
elseif ($payload.cwd -and (Test-Path -LiteralPath ([string] $payload.cwd))) {
    $targetPath = [string] $payload.cwd
}
else {
    $targetPath = (Get-Location).Path
}

if (-not $targetPath -or -not (Test-Path -LiteralPath $targetPath)) {
    Exit-Allow -IsCursor $isCursor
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
    Exit-Allow -IsCursor $isCursor
}

$localEmail = (& git -C $targetPath config --local user.email 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $localEmail -or -not $localEmail.Trim()) {
    Exit-Deny -IsCursor $isCursor -Message "FAENA GUARD (PROTOCOL.md §2.5): '$rel' no tiene 'git config --local user.email' configurado. Consulta team-context.md y configuralo localmente antes de hacer commit/push."
}

$email = $localEmail.Trim()
if ($email -match '(?i)@(gmail|hotmail|outlook|live|yahoo|icloud|protonmail)\.') {
    Exit-Deny -IsCursor $isCursor -Message "FAENA GUARD (PROTOCOL.md §2.5): el email local '$email' en '$rel' parece personal. Configura la identidad corporativa de team-context.md con 'git -C <repo> config --local user.email'."
}

Exit-Allow -IsCursor $isCursor
