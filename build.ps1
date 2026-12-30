param(
    [string]$Version = "1.0.0"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$modRoot = Join-Path $root "mod"
$source = Join-Path $modRoot "APBUMoney"
$dist = Join-Path $root "dist"
$zip = Join-Path $dist "APBUMoney-v$Version.zip"

if (-not (Test-Path -LiteralPath $source -PathType Container)) {
    throw "Mod folder not found: $source"
}

New-Item -ItemType Directory -Path $dist -Force | Out-Null
if (Test-Path -LiteralPath $zip) {
    Remove-Item -LiteralPath $zip -Force
}

Compress-Archive -Path $source -DestinationPath $zip -CompressionLevel Optimal

if (-not (Test-Path -LiteralPath $zip)) {
    throw "Build failed: $zip was not created"
}

Write-Host "Built $zip ($((Get-Item -LiteralPath $zip).Length) bytes)"
