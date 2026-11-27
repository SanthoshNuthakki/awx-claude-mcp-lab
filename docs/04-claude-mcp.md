# 4. Connect Claude to AWX (MCP)

An MCP server exposes AWX's API as tools that Claude can call.

Red Hat ships an official MCP server for Ansible Automation Platform (AAP), but not for
upstream AWX. This lab uses the community package `awx-mcp-server` (version 1.2.0). It is
third-party code: review it, and use a limited token.

## 4.1 Install uv (Windows PowerShell, company proxy off)

```powershell
winget install astral-sh.uv
```

Open a NEW PowerShell window, then get the path of uvx:

```powershell
(Get-Command uvx).Source
```

In Windows PowerShell, `where uvx` prints nothing. Use `Get-Command` or `where.exe uvx`.

## 4.2 Edit the Claude Desktop config

In Claude Desktop: Settings > Extensions > Developer > Edit Config (older versions:
Settings > Developer > Edit Config). Use `claude/claude_desktop_config.example.json` as the
template. Put your uvx path in `command` (double backslashes) and the `claude-svc` token in
`AWX_TOKEN`.

Three details matter:

1. **Start command.** It must be `python -m awx_mcp_server`. Plain `uvx awx-mcp-server` runs
   the package's command-line tool, prints help and exits, so Claude shows "server disconnected".
2. **Address variable.** It is `AWX_BASE_URL`. The PyPI page says `AWX_URL`, but the code does not read it.
3. **Pin the mcp library.** `--with "mcp<2"` is needed. With mcp 2.x the server crashes with
   `'Server' object has no attribute 'list_tools'`. Remove the pin once the package supports mcp 2.

Save, fully quit Claude Desktop (system tray > Quit), and reopen it. Settings > Extensions >
Developer should show `awx` as running.

If the token is rejected, use `AWX_USERNAME` and `AWX_PASSWORD` for `claude-svc` instead of `AWX_TOKEN`.

## 4.3 Requirements while demoing

- k3s and AWX pods running
- `kubectl port-forward` window open (AWX at http://localhost:8080)
- Company proxy (Zscaler) off, so AWX can SSH to the servers
- Claude Desktop restarted after any config change

Never commit the real `claude_desktop_config.json`.

## 4.4 Test prompts

1. Test the AWX connection.
2. List the job templates in AWX.
3. Run lab-ping and tell me if both servers are reachable.
4. Run lab-system-info and summarize the OS and disk space of each server.
5. Run lab-install-nginx, then open the server's IP in a browser, then run lab-remove-nginx.
6. Create a new project in AWX. (Refused: the limited user cannot do this.)
