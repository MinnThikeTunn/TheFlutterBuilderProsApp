# Automated Testnet Seeding Script
[CmdletBinding()]
param(
    [string]$RepoRoot = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $RepoRoot) {
    $RepoRoot = (Get-Item "$PSScriptRoot\..\..\..").FullName
}

Write-Host "=== Stellar Testnet Seeding Automation ===" -ForegroundColor Cyan
Write-Host "Repository root: $RepoRoot"

Push-Location "$RepoRoot\packages\rewards_sdk"
try {
    $dartExe = (Get-Command flutter).Source -replace "flutter.bat", "cache\dart-sdk\bin\dart.exe"
    if (Test-Path $dartExe) {
        & $dartExe run tool/seed_testnet.dart
    } else {
        dart run tool/seed_testnet.dart
    }

    Write-Host "`n[COMPLETE] Store any generated testnet credentials in your local OS keychain or environment variables; never commit or share plaintext key files." -ForegroundColor Green
} finally {
    Pop-Location
}
