[CmdletBinding()]
param([string]$SourceRoot)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($SourceRoot)) {
    $SourceRoot = Split-Path -Parent $PSScriptRoot
}

$headerPath = Join-Path $SourceRoot 'header.php'
$footerPath = Join-Path $SourceRoot 'footer.php'
$headerTemplate = Get-Content -LiteralPath $headerPath -Raw
$footerTemplate = Get-Content -LiteralPath $footerPath -Raw
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$pages = Get-ChildItem -LiteralPath $SourceRoot -File -Filter '*.php' |
    Where-Object { $_.Name -notin @('header.php', 'footer.php') } |
    Sort-Object Name

function Get-PageMetadata {
    param(
        [string]$Content,
        [string]$Name
    )

    $pattern = '\$' + [regex]::Escape($Name) + '\s*=\s*[''\"](?<value>[^''\"]*)[''\"]'
    $match = [regex]::Match($Content, $pattern)
    if ($match.Success) {
        return $match.Groups['value'].Value
    }

    return 'KOS Markets'
}

function Convert-PhpLinks {
    param([string]$Content)

    return [regex]::Replace($Content, '\.php\b', '.html', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
}

foreach ($page in $pages) {
    $source = Get-Content -LiteralPath $page.FullName -Raw
    $title = Get-PageMetadata -Content $source -Name 'title'
    $keywords = Get-PageMetadata -Content $source -Name 'keywords'
    $description = Get-PageMetadata -Content $source -Name 'description'

    $body = [regex]::Replace(
        $source,
        '(?s)^\s*<\?php.*?\?>\s*<\?php\s+include\(\s*["'']header\.php["'']\s*\)\s*\?>\s*',
        ''
    )
    $body = [regex]::Replace(
        $body,
        '<\?php\s+include\(\s*["'']footer\.php["'']\s*\)\s*\?>',
        ''
    )

    $header = $headerTemplate
    $header = $header.Replace('<?= $title; ?>', $title)
    $header = $header.Replace('<?= $keywords; ?>', $keywords)
    $header = $header.Replace('<?= $description; ?>', $description)

    $output = Convert-PhpLinks -Content ($header + [Environment]::NewLine + $body + [Environment]::NewLine + $footerTemplate)
    $output = $output.Replace('https://client.kosmarkets.com', 'https://client.kosbackoffice.com')
    $output = $output.Replace('/js/static-forms.js?v=20260730', '/js/static-forms.js?v=20260812')
    $output = [regex]::Replace($output, '[ \t]+(?=\r?\n)', '')
    $output = $output.Replace("   `t", "`t")
    $destination = Join-Path $SourceRoot ($page.BaseName + '.html')
    [System.IO.File]::WriteAllText($destination, $output, $utf8NoBom)
    Write-Host "Generated $($page.BaseName).html"
}
