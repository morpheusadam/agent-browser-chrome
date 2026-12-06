# Installs the agent-browser CLI (vercel-labs/agent-browser, Apache-2.0) and points it at this browser.
. "$PSScriptRoot\..\settings.ps1"
$ErrorActionPreference = 'Stop'
if (-not (Get-Command npm -EA 0)) { throw 'Node.js (npm) is needed: https://nodejs.org' }
npm install -g agent-browser
[Environment]::SetEnvironmentVariable('AGENT_BROWSER_CDP', "$CdpPort", 'User')   # attach by default, never launch its own Chromium
$env:AGENT_BROWSER_CDP = "$CdpPort"
& "$PSScriptRoot\..\start.ps1"
agent-browser --version
Write-Host "agent-browser attaches to http://127.0.0.1:$CdpPort by default (user env AGENT_BROWSER_CDP)."
Write-Host "Try:  agent-browser tab new https://example.com ; agent-browser snapshot -i"
