# Tags the agent Chrome's windows with their own AppUserModelID + icon, so they never group with your personal Chrome.
. "$PSScriptRoot\settings.ps1"
$m = New-Object System.Threading.Mutex($false, "Global\AgentBrowserTagger_$CdpPort")
if (-not $m.WaitOne(0)) { exit }
Add-Type -Path "$PSScriptRoot\AgentTag.cs"
$ico = "$PSScriptRoot\agent-browser.ico"
$relaunch = "powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$PSScriptRoot\start.ps1`" -Open"
$needle = [regex]::Escape("--user-data-dir=$ProfileDir")
$idle = 0
while ($true) {
  $p = Get-CimInstance Win32_Process -Filter "name='chrome.exe'" |
       Where-Object { $_.CommandLine -match $needle -and $_.CommandLine -notmatch '--type=' } | Select-Object -First 1
  if ($p) { $idle = 0; [void][AgentTag]::Tag([uint32]$p.ProcessId, $ico, $relaunch, $AppId, $AppName) }
  else { $idle++; if ($idle -ge 20) { break } }   # Chrome closed ~1 min -> exit
  Start-Sleep 3
}
