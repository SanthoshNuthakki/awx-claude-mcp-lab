#!/bin/bash
# Resume the AWX lab after the laptop/WSL restarts, then port-forward the UI.
# Usage: bash ~/awx-claude-mcp-lab/scripts/awx-up.sh (keep this window open)
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml

sudo systemctl start k3s
until kubectl get nodes 2>/dev/null | grep -q " Ready"; do
  echo "waiting for k3s..."; sleep 5
done

kubectl rollout status statefulset/awx-demo-postgres-15 -n awx --timeout=600s
kubectl rollout status deployment/awx-demo-task -n awx --timeout=600s
kubectl rollout status deployment/awx-demo-web -n awx --timeout=600s

echo "AWX ready. Open http://localhost:8080  (Ctrl+C to stop)"
kubectl port-forward -n awx svc/awx-demo-service 8080:80 --address 0.0.0.0
