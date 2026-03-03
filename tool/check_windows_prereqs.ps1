[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

function Fail([string]$Message) {
    Write-Host $Message -ForegroundColor Red
    exit 1
}

function Find-VsWhere {
    $candidates = @(
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe",
        "$env:ProgramFiles\Microsoft Visual Studio\Installer\vswhere.exe"
    )

    return $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}

$flutter = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutter) {
    Fail "Flutter was not found in PATH."
}

$vswhere = Find-VsWhere
if (-not $vswhere) {
    Fail "vswhere.exe was not found. Install Visual Studio Build Tools 2022 first."
}

$installations = & $vswhere -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -format json | ConvertFrom-Json
if (-not $installations) {
    Fail "Visual Studio C++ Build Tools were not found."
}

$installation = $installations | Select-Object -First 1
$msvcRoot = Join-Path $installation.installationPath "VC\Tools\MSVC"
if (-not (Test-Path $msvcRoot)) {
    Fail "The MSVC tools directory was not found under $($installation.installationPath)."
}

$atlHeader = Get-ChildItem -Path $msvcRoot -Filter atlbase.h -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $atlHeader) {
    Fail "ATL/MFC headers were not found. Install Visual Studio component Microsoft.VisualStudio.Component.VC.ATLMFC and rerun this script."
}

Write-Host "Flutter executable: $($flutter.Source)" -ForegroundColor Green
Write-Host "Visual Studio installation: $($installation.installationPath)" -ForegroundColor Green
Write-Host "ATL/MFC header: $($atlHeader.FullName)" -ForegroundColor Green
Write-Host ""
flutter doctor -v
