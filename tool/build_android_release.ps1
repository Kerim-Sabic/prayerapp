[CmdletBinding()]
param(
    [switch]$BuildAppBundle
)

$ErrorActionPreference = "Stop"

function Fail([string]$Message) {
    Write-Host $Message -ForegroundColor Red
    exit 1
}

$root = Split-Path -Parent $PSScriptRoot
$keyProperties = Join-Path $root "android\key.properties"
$distDir = Join-Path $root "dist\android"
$apkSource = Join-Path $root "build\app\outputs\flutter-apk\app-release.apk"
$aabSource = Join-Path $root "build\app\outputs\bundle\release\app-release.aab"

if (-not (Test-Path $keyProperties)) {
    Fail "android/key.properties is missing. Copy android/key.properties.example to android/key.properties and fill in your keystore values first."
}

flutter pub get
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

flutter build apk --release
if ($LASTEXITCODE -ne 0) {
    Write-Host "The Android release build failed. If flutter doctor reports missing Android cmdline-tools or unaccepted licenses, fix those first." -ForegroundColor Yellow
    exit $LASTEXITCODE
}

New-Item -ItemType Directory -Force -Path $distDir | Out-Null
Copy-Item -Path $apkSource -Destination (Join-Path $distDir "Manarah-release.apk") -Force

if ($BuildAppBundle) {
    flutter build appbundle --release
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
    Copy-Item -Path $aabSource -Destination (Join-Path $distDir "Manarah-release.aab") -Force
}

Write-Host ""
Write-Host "Android release artifacts created in $distDir" -ForegroundColor Green
