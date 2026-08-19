# azure-aks-platform

Personal AKS lab. I built it to have one place where Terraform, GitHub Actions, and a cluster actually live together — not a screenshot of `kubectl get nodes`.

This is **not** a production landing zone. Node size is small, SKU is Free, and there is no private cluster. If you leave it running, Azure will charge you. `terraform destroy` when you are done.

## What it creates

| Piece | Why it's here |
| --- | --- |
| Resource group + VNet | Cluster sits on its own subnet (`10.40.0.0/22`) |
| AKS | Azure CNI, Azure network policy, workload identity on |
| ACR (Basic) | AKS kubelet gets `AcrPull` |
| Key Vault | RBAC, kubelet is `Key Vault Secrets User` |

Helm values for kube-prometheus-stack are in `helm/`. They are **not** applied by Terraform. I install that after `kubectl` works.

## Layout

```
main.tf                 resources
variables.tf / outputs.tf
terraform.tfvars.example
.github/workflows/      fmt + validate (no apply)
helm/                   Grafana/Prometheus values
k8s/                    namespace stub
```

State stays local unless you uncomment the Azure backend in `versions.tf`. Do not commit `*.tfstate` or `*.tfvars`.

## Run it

Needs: Azure CLI, Terraform >= 1.6, a subscription with AKS quota in the region you pick.

```bash
az login
az account set --subscription "<id>"

cp terraform.tfvars.example terraform.tfvars
# edit subscription_id

terraform init
terraform plan
terraform apply
```

Credentials:

```bash
az aks get-credentials --resource-group <rg> --name <aks>
kubectl get nodes
```

Optional monitoring:

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm upgrade --install mon prometheus-community/kube-prometheus-stack \
  -n monitoring --create-namespace \
  -f helm/kube-prometheus-stack.values.yaml
```

Tear down:

```bash
terraform destroy
```

If destroy hangs on the Key Vault, check soft-delete in the portal. Purge protection is off in this lab on purpose.

## CI

The workflow only formats and validates. Plan/apply need an Azure identity (OIDC). I left that out so this repo can stay public without a service principal sitting in Actions secrets.

## Notes I actually care about

- `Standard_B2s` + 1 node is enough to prove the wiring. It is not enough for a real workload.
- Names get a random suffix so you can apply twice without colliding.
- I used Azure Linux nodes. Change `os_sku` if you prefer Ubuntu.

## License

MIT. Use it, fork it, break it.
