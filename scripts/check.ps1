$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$failed = $false

function Fail($message) {
    Write-Host "FAIL: $message" -ForegroundColor Red
    $script:failed = $true
}

function Pass($message) {
    Write-Host "PASS: $message" -ForegroundColor Green
}

$files = Get-ChildItem -LiteralPath $repoRoot -Recurse -File |
    Where-Object {
        $_.FullName -notmatch '\\.git\\' -and
        $_.FullName -notmatch '\\node_modules\\'
    }

$secretPatterns = @(
    'sk-[A-Za-z0-9_-]{20,}',
    'gh[pousr]_[A-Za-z0-9_]{20,}',
    'AKIA[0-9A-Z]{16}',
    '-----BEGIN (RSA |EC |OPENSSH |)PRIVATE KEY-----',
    'Bearer\s+[A-Za-z0-9._~+/=-]{20,}'
)

foreach ($file in $files) {
    $text = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction SilentlyContinue
    if ($null -eq $text) { continue }

    foreach ($pattern in $secretPatterns) {
        if ($text -match $pattern) {
            Fail "Potential secret pattern in $($file.FullName): $pattern"
        }
    }
}

$riskyClaims = @(
    'official\s+partner',
    'official\s+partnership',
    'endorsed\s+by',
    'guaranteed\s+pricing',
    'cheapest',
    'free\s+forever',
    'unlimited\s+tokens',
    'no\s+restrictions'
)

foreach ($file in $files | Where-Object { $_.Extension -in @('.md', '.txt') }) {
    $text = Get-Content -LiteralPath $file.FullName -Raw
    foreach ($claim in $riskyClaims) {
        $matches = [regex]::Matches(
            $text,
            $claim,
            [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
        )
        foreach ($match in $matches) {
            $start = [Math]::Max(0, $match.Index - 80)
            $length = [Math]::Min(180, $text.Length - $start)
            $context = $text.Substring($start, $length)
            $isDisclosure = $context -match '(?i)\b(no|not|does not|do not|without)\b'
            if (-not $isDisclosure) {
                Fail "Risky marketing claim in $($file.FullName): $claim"
            }
        }
    }
}

$markdownFiles = $files | Where-Object { $_.Extension -eq '.md' }
foreach ($file in $markdownFiles) {
    $lines = Get-Content -LiteralPath $file.FullName
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        $matches = [regex]::Matches(
            $line,
            '\[[^\]]+\]\((https?://[^)]+)\)|^\[[^\]]+\]:\s+(https?://\S+)'
        )
        foreach ($match in $matches) {
            $url = if ($match.Groups[1].Success) {
                $match.Groups[1].Value
            } else {
                $match.Groups[2].Value
            }
            if ($url -notmatch 'utm_source=github' -or $url -notmatch 'utm_medium=docs' -or $url -notmatch 'utm_campaign=deepseek_qwen_gateway_guide') {
                Fail "External link missing required UTM params in $($file.FullName):$($i + 1) -> $url"
            }
        }
        if ($line.Length -gt 180 -and $line -notmatch '^\[[^\]]+\]:\s+https?://') {
            Fail "Long Markdown line in $($file.FullName):$($i + 1)"
        }
    }
}

$requiredFiles = @(
    "README.md",
    "LICENSE",
    "docs/setup.md",
    "docs/security.md",
    "docs/model-routing.md",
    "docs/troubleshooting.md",
    "scripts/check.ps1"
)

foreach ($relative in $requiredFiles) {
    $path = Join-Path $repoRoot $relative
    if (-not (Test-Path -LiteralPath $path)) {
        Fail "Missing required file: $relative"
    }
}

if (-not $failed) {
    Pass "Documentation checks completed"
    exit 0
}

exit 1
