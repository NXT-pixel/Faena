#Requires -Version 5.1
<#
.SYNOPSIS
    PostToolUse hook (Edit|Write|MultiEdit) para Claude Code:
      - Si se edita el harness Faena, regenera skills/README.md (si toca SKILL.md) y corre validate-faena.ps1.
      - Si se edita codigo web/frontend en Proyecto/, ejecuta chequeos estaticos rapidos de higiene y seguridad.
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

$filePath = $null
if ($payload.tool_input -and $payload.tool_input.file_path) {
    $filePath = [string] $payload.tool_input.file_path
}
if (-not $filePath -or -not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
    exit 0
}

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$normRoot = ($repoRoot -replace '\\', '/').TrimEnd('/')
$normFile = ($filePath -replace '\\', '/')

if (-not $normFile.StartsWith($normRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
    exit 0
}

$rel = $normFile.Substring($normRoot.Length).TrimStart('/')

# 1. Cambios dentro del harness Faena
$isSkillFile = $rel -match '^skills/(?:project/)?[^/]+/SKILL\.md$'
$isHarnessDoc = $rel -match '^(rules|skills|commands|agents)/' -or
                $rel -in @('PROTOCOL.md', 'AGENTS.md', 'CLAUDE.md', 'GEMINI.md', 'OPENCODE.md', '.cursorrules')

if ($isHarnessDoc) {
    if ($isSkillFile) {
        $buildScript = Join-Path $repoRoot 'scripts\build-skills-index.ps1'
        if (Test-Path -LiteralPath $buildScript) {
            & $buildScript | Out-Null
        }
    }

    $validateScript = Join-Path $repoRoot 'scripts\validate-faena.ps1'
    if (Test-Path -LiteralPath $validateScript) {
        $output = & $validateScript 2>&1 | Out-String
        if ($LASTEXITCODE -ne 0) {
            [Console]::Error.WriteLine("FAENA VALIDATION FAILED tras editar '$rel':`n$output")
            exit 2
        }
    }
    exit 0
}

# 2. Cambios en codigo web/frontend dentro de Proyecto/ o tenants/<tenant>/Proyecto/
if ($rel -notmatch '^(?:tenants/[^/]+/)?Proyecto/[^/]+/') {
    exit 0
}

if ($rel -match '(^|/)(node_modules|dist|build|\.next|\.angular)/') {
    exit 0
}

$ext = [System.IO.Path]::GetExtension($rel).ToLowerInvariant()
if ($ext -notin @('.ts', '.tsx', '.js', '.jsx', '.html', '.css', '.scss', '.vue')) {
    exit 0
}

$isTestFile = $rel -match '\.(spec|test)\.[jt]sx?$'
$content = [System.IO.File]::ReadAllText($filePath)
$blockers = New-Object System.Collections.ArrayList
$warnings = New-Object System.Collections.ArrayList

if ($content -match '-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----') {
    [void] $blockers.Add('Clave privada quemada detectada en el archivo.')
}

if (-not $isTestFile) {
    if ($content -match '(?m)^\s*debugger\s*;?\s*$') {
        [void] $blockers.Add('Sentencia debugger detectada (rules/web.md §5).')
    }
    if ($content -cmatch '\beval\s*\(' -or $content -cmatch '\bnew\s+Function\s*\(') {
        [void] $blockers.Add('Uso de eval() / new Function() detectado (riesgo XSS/inyeccion).')
    }
    if ($content -match '(\.innerHTML\s*=|\.outerHTML\s*=|document\.write\s*\(|dangerouslySetInnerHTML|bypassSecurityTrust)' -and
        $content -notmatch '(?i)(sanitize|DOMPurify|sanitized)') {
        [void] $blockers.Add('Posible sink XSS sin sanitizacion explicita (rules/web.md §3).')
    }
    if ($content -match '\bconsole\.log\s*\(') {
        [void] $warnings.Add('console.log detectado fuera de tests (eliminar antes del paso VERIFY).')
    }
    if ($ext -in @('.ts', '.tsx') -and $content -match ':\s*any\b|@ts-ignore') {
        [void] $warnings.Add('Uso de `: any` o `@ts-ignore` detectado (rules/web.md §5).')
    }
}

if ($warnings.Count -gt 0) {
    [Console]::Error.WriteLine("FAENA WEB LINT ($rel): " + ($warnings -join ' | '))
}

if ($blockers.Count -gt 0) {
    [Console]::Error.WriteLine("FAENA WEB BLOCK ($rel): " + ($blockers -join ' | '))
    exit 2
}

exit 0
