param([switch]$Open)
# Starts the real Chrome on its own profile with CDP enabled (no automation flags, so Cloudflare & Google logins behave).
. "$PSScriptRoot\settings.ps1"
$a = @("--user-data-dir=$ProfileDir", "--remote-debugging-port=$CdpPort", '--no-first-run')
if ($Proxy) { $a += "--proxy-server=$Proxy" }
$up = $false
try { Invoke-RestMethod "http://127.0.0.1:$CdpPort/json/version" -TimeoutSec 2 -Proxy $null | Out-Null; $up = $true } catch {}
if (-not $up) {
  Start-Process $ChromeExe -ArgumentList ($a + 'about:blank')
  Start-Sleep 6
} elseif ($Open) {
  Start-Process $ChromeExe -ArgumentList $a   # already running -> new window
}
# give its windows their own taskbar group + icon (single instance, exits when Chrome closes)
Start-Process powershell.exe -WindowStyle Hidden -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File',"$PSScriptRoot\tagger.ps1"
