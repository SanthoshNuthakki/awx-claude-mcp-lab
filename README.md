# AWX + Claude (MCP) Automation Lab

A hands-on lab showing how to **automate multiple servers with AWX (Ansible)** and **control that automation from Claude** through an MCP server.

Claude never logs in to the servers. It asks AWX to run **pre-approved job templates**, and AWX does the work over SSH. That keeps changes auditable and limited to what the team has approved.

```
 Claude Desktop ──(MCP)──> AWX (k3s on laptop) ──(SSH)──> Server 1
                                                  └─(SSH)──> Server 2
```

## What is what

| Piece | What it is |
|---|---|
| **Ansible** | Runs playbooks (YAML) that configure servers |
| **AWX** | Free, open-source upstream of Red Hat Ansible Automation Platform. Adds web UI, REST API, RBAC, scheduling, job history |
| **k3s** | Lightweight Kubernetes. AWX is deployed on it by the AWX Operator |
| **MCP** | Model Context Protocol. Lets Claude call tools, here the AWX API |

## Repository layout

```
playbooks/   Ansible playbooks used by AWX job templates
k8s/         Kustomize files to deploy the AWX Operator and an AWX instance
scripts/     Helper script to resume the lab after a laptop restart
claude/      Example Claude Desktop MCP configuration (no secrets)
docs/        Step-by-step guides and the demo script
```

## Quick start (read in this order)

1. [docs/01-laptop-setup.md](docs/01-laptop-setup.md): WSL2, k3s, AWX on your laptop
2. [docs/02-aws-servers.md](docs/02-aws-servers.md): two target servers
3. [docs/03-awx-configuration.md](docs/03-awx-configuration.md): credentials, inventory, project, job templates, limited Claude user
4. [docs/04-claude-mcp.md](docs/04-claude-mcp.md): connect Claude to AWX
5. [docs/05-demo-script.md](docs/05-demo-script.md): what to say and run when demoing
6. [docs/06-troubleshooting.md](docs/06-troubleshooting.md): problems we hit and how we fixed them
7. [docs/07-patching-usecase.md](docs/07-patching-usecase.md): Use case: stop services, patch, start services through Claude

## Versions used in this lab (Nov 2026)

- AWX Operator `2.19.1`
- k3s `v1.37.1+k3s1`
- Ubuntu on WSL2 (Windows laptop)
- MCP server: community package awx-mcp-server 1.2.0, run with the mcp library pinned below version 2 (third party, review before use)

## Security rules for this repo

- **Never commit** passwords, API tokens, private keys (`*.pem`, `awx_lab`), or your real `claude_desktop_config.json`.
- Give Claude a **limited AWX user**, not `admin`.
- The lab uses plain HTTP on `localhost`. Do not do that in production.
