# Chromium option

The agent browser can run on a **portable Chromium** instead of the installed Google Chrome. Nothing is installed system-wide: it lives in `chromium\app` next to these scripts and gets the same name, logo and taskbar group as the Chrome version.

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -Chromium
```

That downloads Chromium from this repo's release (or run `chromium\get-chromium.ps1` yourself), switches `$Browser` to `'chromium'` in `settings.ps1` and creates the shortcuts.

## Chrome or Chromium?

| | Google Chrome | Chromium |
|---|---|---|
| Sign in to Google accounts (Gmail, Ads, Search Console) | Yes | No: Google blocks sign-in on builds without Google API keys |
| Other sites (logins, cookies stay) | Yes | Yes |
| Needs Chrome installed | Yes | No, portable |
| Auto-updates | Yes | No, run `get-chromium.ps1` with a newer `-Url` |
| Proprietary codecs / Widevine | Yes | Codecs yes in this build, no Widevine |

Use Chrome when agents need your Google accounts. Use Chromium for a clean, portable browser on machines without Chrome, CI boxes or throwaway work.

## Rules that still apply

- Chromium gets its **own profile** (`AgentProfile-Chromium`). Never point Chrome and Chromium at the same profile: cookies are encrypted per binary (App-Bound Encryption), so the other binary sees every site as logged out.
- Agents attach over CDP exactly as before (`--cdp 9222`).

## The bundled build

`chromium-158.0.8127.108-win64.7z` on the release page is the stable Windows x64 build from [Hibbiki/chromium-win64](https://github.com/Hibbiki/chromium-win64) (v158.0.8127.108-r1727472), repackaged unchanged. Chromium is open source under a BSD-style licence; its notices are in `chromium\app\` after extraction (`credits.html` is reachable at `chrome://credits`).
