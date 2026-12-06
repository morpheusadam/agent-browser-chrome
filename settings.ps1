# Edit these to taste. Every other script reads this file.
$ChromeExe  = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$ProfileDir = "$env:USERPROFILE\AgentProfile"   # separate Chrome user-data-dir for the agent
$CdpPort    = 9222                              # remote debugging port agents attach to
$Proxy      = ''                                # e.g. 'http://127.0.0.1:10808' ; empty = no proxy
$AppName    = 'Agent Browser'
$AppId      = 'AgentBrowser.Chrome'             # taskbar AppUserModelID (own group + icon)
$ThemeColor = '#D97757'                         # default Chrome colour for a NEW profile (warm terracotta, light mode); '' = Chrome default
