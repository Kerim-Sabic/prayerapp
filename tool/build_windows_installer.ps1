[CmdletBinding()]
param(
    [switch]$SkipPrereqCheck
)

$ErrorActionPreference = "Stop"

function Fail([string]$Message) {
    Write-Host $Message -ForegroundColor Red
    exit 1
}

function Find-Iscc {
    $command = Get-Command iscc.exe -ErrorAction SilentlyContinue
    if ($command) {
        return $command.Source
    }

    $candidates = @(
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
    )

    return $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}

$root = Split-Path -Parent $PSScriptRoot
$pubspecPath = Join-Path $root "pubspec.yaml"
$checkScript = Join-Path $PSScriptRoot "check_windows_prereqs.ps1"
$issPath = Join-Path $root "installer\windows\Manarah.iss"
$buildDir = Join-Path $root "build\windows\x64\runner\Release"
$stageDir = Join-Path $root "dist\windows\Manarah"
$outputDir = Join-Path $root "dist\windows"
$iconPath = Join-Path $root "windows\runner\resources\app_icon.ico"

if (-not $SkipPrereqCheck) {
    & $checkScript
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

$versionLine = Select-String -Path $pubspecPath -Pattern '^version:\s*([0-9]+\.[0-9]+\.[0-9]+)'
if (-not $versionLine) {
    Fail "Could not read the app version from pubspec.yaml."
}
$version = $versionLine.Matches[0].Groups[1].Value

flutter pub get
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

flutter build windows --release
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

$exePath = Join-Path $buildDir "Manarah.exe"
if (-not (Test-Path $exePath)) {
    Fail "The Windows build completed without producing Manarah.exe."
}

New-Item -ItemType Directory -Force -Path $stageDir | Out-Null
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null
Remove-Item -Path (Join-Path $stageDir "*") -Recurse -Force -ErrorAction SilentlyContinue
Copy-Item -Path (Join-Path $buildDir "*") -Destination $stageDir -Recurse -Force

$iscc = Find-Iscc
if (-not $iscc) {
    Fail "Inno Setup 6 was not found. Install it, then rerun this script."
}

$arguments = @(
    "/DMyAppVersion=$version",
    "/DMyBuildDir=$stageDir",
    "/DMyOutputDir=$outputDir",
    "/DMyAppIcon=$iconPath",
    $issPath
)

& $iscc @arguments
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host ""
Write-Host "Installer created in $outputDir" -ForegroundColor Green
