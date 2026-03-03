[CmdletBinding()]
param(
    [string]$Device,
    [int]$Port = 3000,
    [switch]$Release,
    [switch]$SkipPubGet,
    [switch]$List
)

$ErrorActionPreference = "Stop"

function Get-WebDevices {
    $output = flutter devices --machine | Out-String
    $parsed = $output | ConvertFrom-Json

    return @(
        $parsed |
            Where-Object { $_.targetPlatform -eq "web-javascript" } |
            ForEach-Object {
                [PSCustomObject]@{
                    Name = $_.name
                    Id = $_.id
                }
            }
    )
}

$devices = Get-WebDevices

if ($List) {
    if (-not $devices) {
        Write-Host "No Flutter web devices were found."
        exit 1
    }

    Write-Host "Available Flutter web devices:"
    foreach ($webDevice in $devices) {
        Write-Host " - $($webDevice.Name) [$($webDevice.Id)]"
    }
    exit 0
}

if (-not $devices) {
    Write-Host "No Flutter web devices were found." -ForegroundColor Red
    Write-Host "Run 'flutter config --enable-web' and then 'flutter devices'." -ForegroundColor Yellow
    exit 1
}

if (-not $Device) {
    $preferredOrder = @("chrome", "edge", "web-server")
    $selected = $null

    foreach ($preferred in $preferredOrder) {
        $selected = $devices | Where-Object { $_.Id -eq $preferred } | Select-Object -First 1
        if ($selected) {
            break
        }
    }

    if (-not $selected) {
        $selected = $devices | Select-Object -First 1
    }
} else {
    $selected = $devices | Where-Object { $_.Id -eq $Device } | Select-Object -First 1
    if (-not $selected) {
        Write-Host "Requested device '$Device' was not found." -ForegroundColor Red
        Write-Host "Available web devices:" -ForegroundColor Yellow
        foreach ($webDevice in $devices) {
            Write-Host " - $($webDevice.Name) [$($webDevice.Id)]"
        }
        exit 1
    }
}

if (-not $SkipPubGet) {
    flutter pub get
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

$arguments = @("run", "-d", $selected.Id, "--web-port", $Port.ToString())
if ($Release) {
    $arguments += "--release"
}

Write-Host "Launching Manarah on $($selected.Name) [$($selected.Id)] at http://localhost:$Port" -ForegroundColor Green
flutter @arguments
exit $LASTEXITCODE
