# Creates Desktop + Start Menu shortcuts "Agent Browser" with their own icon and AppUserModelID.
# Optional: -Seelen also adds an icon pack for the Seelen UI dock.
#           -Chromium downloads a portable Chromium and uses it instead of Google Chrome.
param([switch]$Seelen, [switch]$Chromium)
if ($Chromium) {
  & "$PSScriptRoot\chromium\get-chromium.ps1"
  $sp = "$PSScriptRoot\settings.ps1"
  (Get-Content $sp -Raw) -replace "\`$Browser\s*=\s*'chrome'", "`$Browser    = 'chromium'" | Set-Content $sp -Encoding utf8 -NoNewline
}
. "$PSScriptRoot\settings.ps1"
if (-not (Test-Path $ChromeExe)) { throw "Browser not found: $ChromeExe" }
Add-Type -Path "$PSScriptRoot\AgentTag.cs"
New-Item -ItemType Directory -Force $ProfileDir | Out-Null
# Seed a warm light theme for a brand-new profile (Chrome's own "custom colour" theme; change it later in Customize Chrome)
$pref = "$ProfileDir\Default\Preferences"
if ($ThemeColor -and -not (Test-Path $pref)) {
  New-Item -ItemType Directory -Force "$ProfileDir\Default" | Out-Null
  $argb = [Convert]::ToInt64('FF' + $ThemeColor.TrimStart('#'), 16); if ($argb -gt [int]::MaxValue) { $argb -= 4294967296 }
  "{`"browser`":{`"theme`":{`"user_color2`":$argb,`"color_variant2`":1,`"color_scheme2`":1,`"follows_system_colors`":false}},`"extensions`":{`"theme`":{`"id`":`"user_color_theme_id`"}}}" |
    Set-Content $pref -Encoding ascii
  Write-Host "theme: $ThemeColor (light) seeded"
}
$ws = New-Object -ComObject WScript.Shell
$links = @("$([Environment]::GetFolderPath('Desktop'))\$AppName.lnk", "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\$AppName.lnk")
foreach ($l in $links) {
  $s = $ws.CreateShortcut($l)
  $s.TargetPath = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
  $s.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$PSScriptRoot\start.ps1`" -Open"
  $s.IconLocation = "$PSScriptRoot\agent-browser.ico,0"; $s.WindowStyle = 7
  $s.Description = "$AppName (CDP $CdpPort)"; $s.Save()
  [AgentTag]::SetLinkAumid($l, $AppId)
  Write-Host "shortcut: $l"
}
if ($Seelen) {
  $p = "$env:APPDATA\com.seelen.seelen-ui\iconpacks\agent-browser"
  New-Item -ItemType Directory -Force $p | Out-Null
  Copy-Item "$PSScriptRoot\agent-browser.png" $p -Force
@"
id: '@local/agent-browser'
metadata:
  displayName: $AppName
  description: Own dock icon for the agent Chrome
missing: null
entries:
- type: unique
  umid: $AppId
  path: $($links[1])
  icon:
    base: agent-browser.png
"@ | Set-Content "$p\metadata.yml" -Encoding utf8
  $sj = "$env:APPDATA\com.seelen.seelen-ui\settings.json"
  if (Test-Path $sj) {
    Copy-Item $sj "$sj.bak-agent-browser" -Force
    $j = Get-Content $sj -Raw | ConvertFrom-Json
    if ($j.activeIconPacks -notcontains '@local/agent-browser') { $j.activeIconPacks = @($j.activeIconPacks) + '@local/agent-browser' }
    $j | ConvertTo-Json -Depth 50 | Set-Content $sj -Encoding utf8
    Write-Host 'Seelen icon pack added (restart Seelen UI once).'
  }
}
Write-Host "Done. Open '$AppName' from the Desktop, sign in once, then attach agents to http://127.0.0.1:$CdpPort"
