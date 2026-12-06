# agent-browser on the Agent Browser

[agent-browser](https://github.com/vercel-labs/agent-browser) is a browser CLI made for AI agents. Instead of screenshots or raw HTML, it gives the agent a short accessibility snapshot with `@e` references to click and fill, which costs far fewer tokens.

Out of the box it launches its own Chromium. Here it **attaches** to the always-logged-in Agent Browser instead, so the agent works with your real logins.

## Install

```powershell
powershell -ExecutionPolicy Bypass -File agent-browser\install-agent-browser.ps1
```

This installs the CLI with npm, sets `AGENT_BROWSER_CDP=9222` for your user and starts the browser.

## A session

```bash
export AGENT_BROWSER_SESSION=my-task        # own session name per agent
agent-browser tab new https://example.com   # work in your OWN new tab
agent-browser snapshot -i                   # interactive elements with @e refs
agent-browser click @e3
agent-browser fill @e5 "hello"
agent-browser press Enter
agent-browser read                          # page as agent-readable text
agent-browser screenshot shot.png
agent-browser tab close                     # close only the tab you opened
```

Run `agent-browser skills get core` for the full, version-matched guide.

## Do not

- `agent-browser --profile <AgentProfile>`: that launches a *different* Chromium on the profile. It can't decrypt Chrome's cookies, and every account gets logged out.
- `close --all`: other agents may be using the browser.
- Launching another Chrome with a fresh or temporary `--user-data-dir` because the port looks busy. Run `start.ps1` instead; it reuses the running browser.

[AGENTS.md](AGENTS.md) has these rules in a form you can paste into `CLAUDE.md` / `AGENTS.md`.
