# 4. Connect Claude to AWX (MCP)

An MCP server exposes AWX's API as tools that Claude can call.

Red Hat ships an official MCP server for Ansible Automation Platform (AAP), but not for
upstream AWX. This lab uses the community package `awx-mcp-server` (49 tools covering job
templates, jobs, projects, inventories and more). It is third-party code: review it and
use a limited token.

Settings it reads: `AWX_URL` (required), `AWX_TOKEN` or `AWX_USERNAME` and `AWX_PASSWORD`,
and `AWX_VERIFY_SSL`.

## 4.1 Install uv (Windows PowerShell)

```powershell
winget install astral-sh.uv
```

Reopen PowerShell, then run `uvx --version` and `where uvx`.
If your network intercepts HTTPS, install with the proxy off or with your company certificate trusted.

## 4.2 Configure Claude Desktop

**Settings > Developer > Edit Config** opens `claude_desktop_config.json`.
Use `claude/claude_desktop_config.example.json` from this repo as the template,
and replace `PASTE_TOKEN_HERE` with the `claude-svc` token.

If Claude cannot find `uvx`, use the full path from `where uvx` in `"command"`.
Fully quit Claude Desktop (system tray > Quit), start the port-forward, then reopen it.
**Settings > Developer** should show `awx` as running.

If the token is rejected, try `AWX_USERNAME` and `AWX_PASSWORD` for `claude-svc` instead.

## 4.3 Requirements while demoing

- k3s and AWX pods running
- `kubectl port-forward` window open (AWX at http://localhost:8080)
- Claude Desktop restarted after any config change

Never commit the real `claude_desktop_config.json`.
