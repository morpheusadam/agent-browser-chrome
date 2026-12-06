# Downloads a portable, stable Chromium (Windows x64) into chromium\app.
# Default source: the Chromium asset attached to this repo's GitHub release,
# with the original Hibbiki/chromium-win64 build as a fallback mirror.
param(
  [string]$Url = 'https://github.com/morpheusadam/agent-browser-chrome/releases/download/v1.1.0/chromium-158.0.8127.108-win64.7z',
  [string]$Mirror = 'https://github.com/Hibbiki/chromium-win64/releases/download/v158.0.8127.108-r1727472/chrome.7z',
  [string]$Proxy = ''
)
$ErrorActionPreference = 'Stop'
$dest = Join-Path $PSScriptRoot 'app'
$exe  = Join-Path $dest 'chrome.exe'
if (Test-Path $exe) { Write-Host "Chromium already here: $exe"; return }
$tmp = Join-Path $env:TEMP 'agent-browser-chromium.7z'
Write-Host "Downloading Chromium (~440 MB)..."
foreach ($u in @($Url, $Mirror)) {
  $curl = @('-L', '--fail', '-o', $tmp, $u); if ($Proxy) { $curl = @('-x', $Proxy) + $curl }
  & curl.exe @curl
  if ($LASTEXITCODE -eq 0) { break }
  Write-Host "Failed: $u"
}
if ($LASTEXITCODE -ne 0) { throw "Download failed ($LASTEXITCODE)" }
$x = Join-Path $env:TEMP 'agent-browser-chromium'
Remove-Item $x -Recurse -Force -EA 0; New-Item -ItemType Directory -Force $x | Out-Null
tar -xf $tmp -C $x            # Windows 10/11 tar (libarchive) reads .7z
$found = Get-ChildItem $x -Recurse -Filter chrome.exe | Select-Object -First 1
if (-not $found) { throw 'chrome.exe not found in the archive' }
Remove-Item $dest -Recurse -Force -EA 0
Move-Item $found.DirectoryName $dest
Remove-Item $tmp, $x -Recurse -Force -EA 0
Write-Host "Chromium ready: $exe  ($((Get-Item $exe).VersionInfo.ProductVersion))"
