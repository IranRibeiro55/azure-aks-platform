# Smoke test after apply. Requires kubectl context already set.
set -euo pipefail
kubectl apply -f k8s/namespace-apps.yaml
kubectl apply -f k8s/whoami.yaml
kubectl -n apps rollout status deploy/whoami --timeout=120s
kubectl -n apps get pods,svc
