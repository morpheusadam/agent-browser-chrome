#!/usr/bin/env bash
# agent-browser attached to the running Agent Browser (CDP 9222)
export AGENT_BROWSER_CDP=9222 AGENT_BROWSER_SESSION=example
agent-browser tab new https://news.ycombinator.com
agent-browser snapshot -i | head -40
agent-browser read | head -20
agent-browser tab close
