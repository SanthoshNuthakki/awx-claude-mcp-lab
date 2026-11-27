# 5. Demo script (about 10 minutes)

## Before the demo

- [ ] `bash scripts/awx-up.sh` running (AWX at http://localhost:8080)
- [ ] Both target servers up, IPs updated in the AWX inventory
- [ ] `lab-ping` launched once from the UI and green
- [ ] Claude Desktop restarted, `awx` shows running

## Talking points

1. **Problem:** many on-prem servers, repeated manual work.
2. **Approach:** playbooks in Git, run through AWX, with job history and access control.
3. **Claude's role:** a natural-language front end. It runs only approved templates through a limited user.

## Steps

| # | Say to Claude | What to show |
|---|---|---|
| 1 | "Ping AWX, then list the job templates." | Four `lab-*` templates only |
| 2 | "Run lab-ping and tell me if both servers are reachable." | Job in AWX UI, then Claude's summary |
| 3 | "Run lab-system-info and summarize OS and disk space for each server." | Read-only job output |
| 4 | "Run lab-install-nginx and show me the job output." | Change made on both servers |
| 5 | Open `http://<server-ip>` in a browser | "Hello from lab-1, deployed by AWX" |
| 6 | "Run lab-remove-nginx to roll that back." | Rollback |
| 7 | "Create a new project in AWX." | Refused: `claude-svc` lacks permission |

Step 7 shows the guardrail: Claude is limited by AWX RBAC, not by trust.

## Closing

- Everything is in Git, so it is repeatable.
- AWX keeps an audit trail of every job.
- Next steps: approval gates for risky templates, more playbooks, HTTPS, always-on AWX
  (or Red Hat AAP with its official MCP server) for production.

## Screenshots from the lab run

Claude lists the approved job templates in AWX:

![Claude lists the four AWX job templates](images/01-list-job-templates.png)

Claude runs lab-ping and confirms both servers are reachable:

![Claude runs lab-ping on both servers](images/02-run-lab-ping.png)

Claude runs lab-system-info and summarizes OS and disk space:

![Claude runs lab-system-info and summarizes the results](images/03-run-lab-system-info.png)
