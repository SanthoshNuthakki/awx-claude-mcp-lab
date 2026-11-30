# 7. Use case: patch window (stop services, patch, start services)

Before patching a server, its services are stopped. After patching, they are started again.
This use case does that from Claude through AWX, one checked step at a time.

```
stop services  ->  verify stopped  ->  patch  ->  start services  ->  verify running
 (lab-patch-stop)   (lab-svc-status)   (lab-patch-apply)  (lab-patch-start)  (lab-svc-status)
```

## What it does

| AWX job template | Playbook | Changes servers? | What it does |
| --- | --- | --- | --- |
| `lab-svc-install` | `playbooks/install_services.yml` | Yes (one-time) | Installs memcached, redis-server, nginx and starts them |
| `lab-svc-status` | `playbooks/service_status.yml` | No | Shows each service's state and whether a patch window is open |
| `lab-patch-stop` | `playbooks/stop_services.yml` | Yes | Remembers which services are running, stops them in reverse start order, verifies |
| `lab-patch-apply` | `playbooks/patch_servers.yml` | Yes | Refuses to run if a managed service is still running; then `apt upgrade`; optional reboot |
| `lab-patch-start` | `playbooks/start_services.yml` | Yes | Starts exactly the services that were running before, in start order, verifies, closes the window |

The list of services is in one place: `playbooks/vars/services.yml` (start order, dependencies first).

How the memory works: `lab-patch-stop` saves the running services in `/var/lib/patching/running_services.txt`
on each server. `lab-patch-start` reads that file, so a service that was already stopped before the window
is not started by mistake. Running stop twice does not lose the list. The file is deleted after a successful start.

## Setup

1. **Servers.** Two Ubuntu EC2 servers (t3.medium is fine) reachable by SSH, as in `02-aws-servers.md`.
   Update the `ansible_host` IPs in the AWX inventory.
2. **Repo files.** Add to `playbooks/`: `install_services.yml`, `service_status.yml`, `stop_services.yml`,
   `patch_servers.yml`, `start_services.yml`, and `vars/services.yml`. Then in AWX open the project and click
   **Sync**.
3. **Job templates.** Create the five templates from the table above (inventory, project and credential as for
   the other lab templates; **Privilege Escalation on** for all five).
   For all five, tick **Prompt on launch** next to **Limit**. Without this AWX ignores the limit that Claude sends.
   **Leave Prompt on launch next to Variables unticked on all five.** Ticking it lets anyone who can launch
   the template, including Claude, override any variable. Those values win over the playbook's own, so a job
   running as root could be made to delete files or connect in a different way.
4. **Surveys (the only variables Claude may send).** On the two templates below, open the **Survey** tab,
   add one question, then switch the survey **on**.

   | Template | Answer variable name | Answer type | Choices | Default |
   | --- | --- | --- | --- | --- |
   | `lab-patch-apply` | `allow_reboot` | Multiple Choice (single select) | `false`, `true` | `false` |
   | `lab-patch-start` | `start_all` | Multiple Choice (single select) | `false`, `true` | `false` |

   With a survey on and Variables unticked, AWX accepts only the survey's variables at launch.
5. **Claude's access.** Open the `claude-svc` user, **Roles**, add the five new templates with role **Execute**.
6. **Install the services once.** Launch `lab-svc-install`, then `lab-svc-status`: all three should be running.
7. **Check the lock.** As `claude-svc` (through Claude), launch `lab-patch-start` on `lab-1` with the extra
   variable `lock_test=1`. In the AWX job's **Variables**, `lock_test` must not appear. If it does, check step 3.

## Run a patch window with Claude

Paste this as the first message of the chat, so Claude asks before it changes anything:

> Use the AWX tools. Run read-only templates (lab-ping, lab-system-info, lab-svc-status) without asking.
> Before launching lab-svc-install or any lab-patch-* template, show me the template name, the hosts (limit)
> and the variables, and wait for my explicit "yes". After each run, report the result per host.

Then follow these steps. Start with one server (`limit` = `lab-1`), then do the rest.

| # | Say to Claude | What to check |
| --- | --- | --- |
| 1 | "Run lab-svc-status and show me every service on every server." | All running, no open patch window |
| 2 | "Run lab-patch-stop on lab-1, then run lab-svc-status." | lab-1 services stopped, patch window open; lab-2 still running |
| 3 | "Run lab-patch-apply on lab-1 with allow_reboot false." | Packages upgraded; whether a reboot is pending |
| 4 | "Run lab-patch-start on lab-1, then run lab-svc-status." | lab-1 services running again, patch window closed |
| 5 | Repeat 2 to 4 for lab-2 (or all hosts together) | Same result |

Safety check to show your team: ask Claude to run `lab-patch-apply` on a server whose services are still
running. The job fails with "Still running ... Run the stop template first", and nothing is patched.

## Rules for real servers

- Take a snapshot or backup first. This lab does not.
- Patch one host first (`limit`), then widen. The patch template does one host at a time by default.
- Reboots: set `allow_reboot` to true only inside a maintenance window. Services that are enabled start
  by themselves after a reboot, before the start template runs. That is normal; the start template then
  confirms the final state.
- Keep Claude on the limited `claude-svc` user, with Execute rights only on the templates it needs.
- "Wait for my yes" is an instruction to Claude, not a lock: AWX does not enforce it. Where approval must be
  enforced, use an AWX workflow with an approval step, started by a person.
- **Limit** only chooses hosts within the inventory; it does not restrict them. Put only servers that Claude
  may patch in the inventory these templates use.
- The templates stop services but cannot drain a load balancer. Do that first if the servers are behind one.

## Limits of this lab version

- The MCP connector has no workflow tool, so Claude runs the templates one after another. That is why each
  step is verified before the next one.
- If `lab-patch-apply` fails midway, services stay stopped on purpose, so a person looks first. Use
  `lab-patch-start` (or `start_all=true`) after the problem is fixed.
- The AWX server is the laptop in this lab. For production, run AWX on an always-on server.
