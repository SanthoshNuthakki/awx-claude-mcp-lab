# 1. Laptop setup: WSL2, k3s, AWX

Windows laptop. k3s runs only on Linux, so we use Ubuntu on WSL2.

**Resources:** AWX needs about 4 vCPU and 8 GB RAM free, plus 30 GB disk. A 16 GB laptop is comfortable.

## 1.1 Give WSL enough resources

In **Windows PowerShell**:

```powershell
@"
[wsl2]
memory=8GB
processors=4
"@ | Set-Content -Path "$env:USERPROFILE\.wslconfig"
wsl --shutdown
```

Reopen Ubuntu and check: `nproc` (expect 4), `free -h` (about 8 GB), `systemctl is-system-running` (running or degraded).
If systemd is not running, add to `/etc/wsl.conf`:

```ini
[boot]
systemd=true
```

then run `wsl --shutdown` again.

## 1.2 Company network (Zscaler) note

If your company uses Zscaler or a similar proxy, downloads may fail with
`SSL certificate problem: unable to get local issuer certificate`.
Confirm with:

```bash
curl -vI https://get.k3s.io 2>&1 | grep -iE "subject:|issuer:"
```

Options:
- Temporarily turn the proxy off during install (only if company policy allows), or
- Export the company root certificate from Windows and install it in Ubuntu
  (copy the `.crt` to `/usr/local/share/ca-certificates/`, then `sudo update-ca-certificates`).

Never use `curl -k` or disable certificate verification.

## 1.3 Install k3s

```bash
sudo apt update && sudo apt install -y curl git jq
curl -fL https://get.k3s.io -o k3s-install.sh
sudo INSTALL_K3S_VERSION="v1.37.1+k3s1" sh k3s-install.sh --write-kubeconfig-mode 644
echo 'export KUBECONFIG=/etc/rancher/k3s/k3s.yaml' >> ~/.bashrc
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
kubectl get nodes        # wait for Ready
```

Note: download the script first (no `curl | sh`) so failures are visible.

## 1.4 Install the AWX Operator

```bash
git clone https://github.com/<your-github-username>/awx-claude-mcp-lab.git
cd awx-claude-mcp-lab/k8s
kubectl apply -k .
kubectl get pods -n awx -w     # wait for awx-operator-controller-manager 2/2 Running
```

`k8s/kustomization.yaml` already contains an image override. AWX Operator 2.19.1 pulls
`gcr.io/kubebuilder/kube-rbac-proxy`, which Google removed, so the file swaps it for
`quay.io/brancz/kube-rbac-proxy`. Without it the operator pod stays at `1/2 ImagePullBackOff`.

## 1.5 Deploy AWX

```bash
kubectl apply -f awx-demo.yaml
kubectl get pods -n awx -w
```

Takes about 10 to 20 minutes. Ready when `awx-demo-postgres-15-0`, `awx-demo-task-*` (4/4)
and `awx-demo-web-*` (3/3) are `Running` and the migration pod is `Completed`.

## 1.6 Open the UI

WSL2 does not forward the NodePort to Windows `localhost`, so use a port-forward:

```bash
kubectl port-forward -n awx svc/awx-demo-service 8080:80 --address 0.0.0.0
```

Keep that window open and browse to http://localhost:8080 (user `admin`).

Get the admin password:

```bash
kubectl get secret awx-demo-admin-password -n awx -o jsonpath="{.data.password}" | base64 -d; echo
```

## 1.7 After a laptop restart

Run `bash scripts/awx-up.sh` from the repo. It starts k3s, waits for the AWX pods and re-creates the port-forward.
Data (database, templates, tokens) is kept on disk.
