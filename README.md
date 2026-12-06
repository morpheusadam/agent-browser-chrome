# Agent Browser for Chrome (Windows)

A separate, always-logged-in Chrome for AI agents (Claude Code, [agent-browser](https://github.com/vercel-labs/agent-browser), Playwright, Puppeteer) that sits next to your personal Chrome without mixing with it.

- Real `chrome.exe` on its own profile with the DevTools port open (default `9222`). Agents attach over CDP.
- You sign in to Google and other sites once, and those logins stay.
- It gets its own Desktop and Start Menu shortcut, icon and taskbar group, so you can tell it apart from your own Chrome at a glance.
- Optional proxy per browser (`--proxy-server`).
- Optional dock icon for [Seelen UI](https://github.com/eythaann/Seelen-UI).

## Why agents keep getting logged out

Since Chrome 127, cookies are protected with **App-Bound Encryption**: the key only works for the browser binary that wrote them. Suppose a tool opens your profile with a *different* Chromium build, such as Playwright's bundled Chromium (`ms-playwright\chromium-*`) or `agent-browser --profile <dir>`. That build can't decrypt the cookies, so every site looks logged out, and Chrome may throw the cookies away.

The fix is to never launch a second browser binary on the profile. Start the real Chrome yourself with `--remote-debugging-port` and have agents **attach** to it:

```bash
agent-browser --cdp 9222 tab new https://example.com
# or set it once:  AGENT_BROWSER_CDP=9222
```

Starting Chrome with no automation flags also helps with Cloudflare and Google sign-in, both of which block browsers launched in automation mode.

## Install

1. Download or clone this repo to a permanent folder, for example `C:\Tools\agent-browser-chrome`.
2. Edit `settings.ps1`: the profile folder, CDP port, proxy and name.
3. Run:
   ```powershell
   powershell -ExecutionPolicy Bypass -File install.ps1          # shortcuts
   powershell -ExecutionPolicy Bypass -File install.ps1 -Seelen  # + Seelen UI dock icon
   ```
4. Open **Agent Browser** from the Desktop and sign in to your accounts once.

Agents can run `start.ps1` before they work. It does nothing if the browser is already up on the port, and starts it otherwise.

## Keep it apart from your personal Chrome

If the agent profile is signed in to Chrome with the **same Google account** as your own Chrome, Chrome Sync carries its theme and settings over to your browser. In the agent browser, go to `chrome://settings/syncSetup/advanced` and turn off at least **Themes, Settings, Extensions and Apps**. Better still, use a separate Google account for the agent.

## Files

| File | What it does |
|---|---|
| `settings.ps1` | Your settings (Chrome path, profile, port, proxy, name, AppUserModelID) |
| `start.ps1` | Starts Chrome on the agent profile with CDP; `-Open` opens a new window if it is already running |
| `tagger.ps1` + `AgentTag.cs` | Small background helper that gives the agent Chrome's windows their own AppUserModelID and icon (own taskbar group). Only one copy runs, and it quits about a minute after Chrome closes |
| `install.ps1` | Creates the shortcuts, with the same AppUserModelID, and optionally the Seelen UI icon pack |
| `agent-browser.ico/png` | The icon |
| `make-icon.py` | Redraws the icon (needs Python + Pillow) if you want other colours |

## Default look

A new profile starts with a warm, light Chrome theme in terracotta (`#D97757`) on cream, so the agent browser looks different from your own Chrome straight away. Set `$ThemeColor` in `settings.ps1` before running `install.ps1` to pick another colour, or `''` to keep Chrome's default. It only applies to a profile that doesn't exist yet; after that, change it in Chrome under Customize Chrome.

## Notes

- Windows 10/11, Windows PowerShell 5.1. No admin rights and nothing to install.
- The DevTools port only listens on `127.0.0.1`. Any local program can still drive the browser through it, so use this profile for agent work and keep your banking in your personal browser.

## License

MIT
