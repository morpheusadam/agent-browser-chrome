## Browser (paste into CLAUDE.md / AGENTS.md)

- Use the `agent-browser` CLI attached to the Agent Browser on CDP 9222 (`AGENT_BROWSER_CDP=9222`). If the port is down, run `start.ps1` from the agent-browser-chrome folder first.
- Flow: `export AGENT_BROWSER_SESSION=<own-name>` → `agent-browser tab new <url>` → `snapshot -i` → `click @eN` / `fill @eN "text"` → `tab close`.
- Work only in tabs you opened, and close them when done. Never `close --all`.
- Never pass `--profile`, never launch Chrome/Chromium with another `--user-data-dir`, incognito or a fresh profile: the logins live only in the agent profile.
- Never change the browser's theme, settings or sync options.
