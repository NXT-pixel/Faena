#Requires -Version 5.1
<#
.SYNOPSIS
    Post-edit hook compartido:
      - Claude Code: PostToolUse (Edit|Write|MultiEdit)
      - Codex CLI: PostToolUse (apply_patch)
      - Cursor: afterFileEdit (file_path top-level)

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

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$normRoot = ($repoRoot -replace '\\', '/').TrimEnd('/')

function Resolve-TargetFiles {
    param($Payload, [string]$RepoRoot)

    $paths = New-Object System.Collections.Generic.List[string]

    # Cursor afterFileEdit: file_path at top level
    if ($Payload.file_path) { $paths.Add([string]$Payload.file_path) }
    if ($Payload.path -and -not $Payload.tool_input) { $paths.Add([string]$Payload.path) }

    if ($Payload.tool_input) {
        $ti = $Payload.tool_input
        if ($ti -is [string]) {
            foreach ($m in [regex]::Matches($ti, '(?m)^\*\*\* (?:Update|Add) File:\s*(.+?)\s*$')) {
                $paths.Add($m.Groups[1].Value.Trim())
            }
        }
        else {
            if ($ti.file_path) { $paths.Add([string]$ti.file_path) }
            if ($ti.path)      { $paths.Add([string]$ti.path) }
            if ($ti.files) {
                foreach ($f in $ti.files) { $paths.Add([string]$f) }
            }
            foreach ($patchProp in @('patch', 'input', 'diff', 'raw')) {
                if ($ti.PSObject.Properties[$patchProp] -and $ti.$patchProp) {
                    $patchText = [string]$ti.$patchProp
                    foreach ($m in [regex]::Matches($patchText, '(?m)^\*\*\* (?:Update|Add) File:\s*(.+?)\s*$')) {
                        $paths.Add($m.Groups[1].Value.Trim())
                    }
                }
            }
        }
    }

    $resolved = New-Object System.Collections.Generic.List[string]
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

    foreach ($p in $paths) {
        if (-not $p) { continue }
        $full = if ([System.IO.Path]::IsPathRooted($p)) { $p } else { Join-Path $RepoRoot $p }
        if ((Test-Path -LiteralPath $full -PathType Leaf) -and $seen.Add($full)) {
            $resolved.Add($full)
        }
    }
    return $resolved
}

$targetFiles = Resolve-TargetFiles -Payload $payload -RepoRoot $repoRoot
if ($targetFiles.Count -eq 0) {
    exit 0
}

$ranHarnessCheck = $false
$allBlockers = New-Object System.Collections.ArrayList
$allWarnings = New-Object System.Collections.ArrayList

foreach ($filePath in $targetFiles) {
    $normFile = ($filePath -replace '\\', '/')
    if (-not $normFile.StartsWith($normRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        continue
    }

    $rel = $normFile.Substring($normRoot.Length).TrimStart('/')

    # 1. Cambios dentro del harness Faena
    $isSkillFile = $rel -match '^skills/(?:project/)?[^/]+/SKILL\.md$'
    $isHarnessDoc = $rel -match '^(rules|skills|commands|agents)/' -or
                    $rel -match '^\.(claude|codex|cursor)/' -or
                    $rel -in @('PROTOCOL.md', 'AGENTS.md', 'CLAUDE.md', 'GEMINI.md', 'OPENCODE.md', '.cursorrules')

    if ($isHarnessDoc) {
        if ($isSkillFile) {
            $buildScript = Join-Path $repoRoot 'scripts\build-skills-index.ps1'
            if (Test-Path -LiteralPath $buildScript) {
                & $buildScript | Out-Null
            }
        }

        if (-not $ranHarnessCheck) {
            $ranHarnessCheck = $true
            $validateScript = Join-Path $repoRoot 'scripts\validate-faena.ps1'
            if (Test-Path -LiteralPath $validateScript) {
                $output = & $validateScript 2>&1 | Out-String
                if ($LASTEXITCODE -ne 0) {
                    [void] $allBlockers.Add("FAENA VALIDATION FAILED tras editar '$rel':`n$output")
                }
            }
        }
        continue
    }

    # 2. Cambios en codigo web/frontend dentro de Proyecto/ o tenants/<tenant>/Proyecto/
    if ($rel -notmatch '^(?:tenants/[^/]+/)?Proyecto/[^/]+/') {
        continue
    }
    if ($rel -match '(^|/)(node_modules|dist|build|\.next|\.angular)/') {
        continue
    }

    $ext = [System.IO.Path]::GetExtension($rel).ToLowerInvariant()
    if ($ext -notin @('.ts', '.tsx', '.js', '.jsx', '.html', '.css', '.scss', '.vue')) {
        continue
    }

    $isTestFile = $rel -match '\.(spec|test)\.[jt]sx?$'
    $content = [System.IO.File]::ReadAllText($filePath)

    if ($content -match '-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----') {
        [void] $allBlockers.Add("$rel`: Clave privada quemada detectada en el archivo.")
    }

    if (-not $isTestFile) {
        if ($content -match '(?m)^\s*debugger\s*;?\s*$') {
            [void] $allBlockers.Add("$rel`: Sentencia debugger detectada (rules/web.md §5).")
        }
        if ($content -cmatch '\beval\s*\(' -or $content -cmatch '\bnew\s+Function\s*\(') {
            [void] $allBlockers.Add("$rel`: Uso de eval() / new Function() detectado (riesgo XSS/inyeccion).")
        }
        if ($content -match '(\.innerHTML\s*=|\.outerHTML\s*=|document\.write\s*\(|dangerouslySetInnerHTML|bypassSecurityTrust)' -and
            $content -notmatch '(?i)(sanitize|DOMPurify|sanitized)') {
            [void] $allBlockers.Add("$rel`: Posible sink XSS sin sanitizacion explicita (rules/web.md §3).")
        }
        if ($content -match '\bconsole\.log\s*\(') {
            [void] $allWarnings.Add("$rel`: console.log detectado fuera de tests (eliminar antes de VERIFY).")
        }
        if ($ext -in @('.ts', '.tsx') -and $content -match ':\s*any\b|@ts-ignore') {
            [void] $allWarnings.Add("$rel`: Uso de `: any` o `@ts-ignore` detectado (rules/web.md §5).")
        }
    }
}

if ($allWarnings.Count -gt 0) {
    [Console]::Error.WriteLine("FAENA WEB LINT: " + ($allWarnings -join ' | '))
}

if ($allBlockers.Count -gt 0) {
    [Console]::Error.WriteLine("FAENA BLOCK:`n" + ($allBlockers -join "`n"))
    exit 2
}

exit 0
