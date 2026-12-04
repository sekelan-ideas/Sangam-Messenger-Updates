<#
.SYNOPSIS
  Packages the built Sangam Windows Electron app into an MSIX package for the
  free Microsoft Store Individual Developer account (https://storedeveloper.microsoft.com/).
#>
param(
    [Parameter(Mandatory=$true)][string]$StoreIdentityName,
    [Parameter(Mandatory=$true)][string]$StorePublisherCN,
    [string]$Version = "2.15.0.0",
    [string]$UnpackedDir = ".\dist\win-unpacked",
    [string]$OutMsix = ".\dist\SangamMessenger-x64.msix"
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path $UnpackedDir)) {
    throw "Unpacked Electron build not found at '$UnpackedDir'. Run 'npm run build' first."
}

$MakeAppx = Get-ChildItem "C:\Program Files (x86)\Windows Kits\10\bin\*\x64\makeappx.exe" -ErrorAction SilentlyContinue |
            Sort-Object FullName -Descending | Select-Object -First 1
if (-not $MakeAppx) {
    throw "Windows 10/11 SDK makeappx.exe not found. Install Windows SDK via Visual Studio Installer or winget install Microsoft.WindowsSDK."
}

$Manifest = (Get-Content ".\AppxManifest.xml.template" -Raw) `
    -replace "__STORE_IDENTITY_NAME__", $StoreIdentityName `
    -replace "__STORE_PUBLISHER_CN__", $StorePublisherCN `
    -replace "2\.15\.0\.0", $Version

Set-Content -Path (Join-Path $UnpackedDir "AppxManifest.xml") -Value $Manifest -Encoding UTF8
Write-Host "Packing MSIX using $($MakeAppx.FullName)..." -ForegroundColor Cyan
& $MakeAppx.FullName pack /d $UnpackedDir /p $OutMsix /o
Write-Host "MSIX ready: $OutMsix — upload to Partner Center (Store signs it automatically)." -ForegroundColor Green
