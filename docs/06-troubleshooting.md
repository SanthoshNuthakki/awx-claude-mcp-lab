# 6. Troubleshooting (problems we actually hit)

| Symptom | Cause | Fix |
|---|---|---|
| AWX pods Pending or crashing on a small cloud VM | `t3.medium` (2 vCPU, 4 GB) is too small | Need 4 vCPU and 8 GB or more |
| `curl: (60) SSL certificate ... unable to get local issuer certificate` | Company proxy (for example Zscaler) re-signs HTTPS | Trust the company root certificate in Ubuntu, or turn the proxy off if policy allows. Never use `curl -k` |
| `curl -sfL ... \| sh` prints nothing, then `kubectl: command not found` | `-s` and `-f` hid the download error and an empty script ran | Download the script to a file first, run it, read the errors |
| Operator pod `1/2 ImagePullBackOff`, image `gcr.io/kubebuilder/kube-rbac-proxy` | That registry was shut down | Use the `images:` override in `k8s/kustomization.yaml`, then `kubectl apply -k .` |
| `kubectl apply` ran but `awx-demo.yaml` is missing | Pasted several commands at once; `kubectl wait` blocked the rest | Paste one block at a time |
| Browser: `localhost refused to connect` on port 30080 | WSL2 does not forward the NodePort to Windows | `kubectl port-forward -n awx svc/awx-demo-service 8080:80 --address 0.0.0.0`, then use port 8080 |
| After restart, AWX not reachable | k3s or port-forward not running | Run `bash scripts/awx-up.sh`, keep the window open |
| Job fails with SSH timeout to servers | Outbound SSH blocked, wrong IP, or security group closed | Test `ssh -i ~/.ssh/awx_lab ubuntu@<ip>` from Ubuntu; fix `ansible_host` |
| Project sync fails | Repo is private or unreachable | Make it public, or add a Source Control credential |
| MCP server not shown in Claude | JSON error, `uvx` not on PATH, or Claude not fully restarted | Fix JSON, use the full `uvx` path, quit from the system tray and reopen |
| MCP token rejected | Token auth may not be supported by that version | Use `AWX_USERNAME` and `AWX_PASSWORD` for `claude-svc` |

## Useful commands

```bash
kubectl get pods -n awx
kubectl describe pod <pod> -n awx | tail -20
kubectl logs -f deploy/awx-operator-controller-manager -n awx -c awx-manager
sudo systemctl status k3s --no-pager
```
| Claude: `awx` shows "server disconnected" and the log prints the command-line help | `uvx awx-mcp-server` runs the CLI, not the MCP server | Use args `--from awx-mcp-server python -m awx_mcp_server` |
| Claude: log shows `'Server' object has no attribute 'list_tools'` | mcp library 2.x is not supported by awx-mcp-server 1.2.0 | Add `--with "mcp<2"` to the args; also use `AWX_BASE_URL` instead of `AWX_URL` |
