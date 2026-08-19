# azure-aks-platform

AKS lab I can actually demo. Terraform builds the network and the cluster; GitHub Actions can `plan` against Azure using **OIDC** (no client secret in the repo).

Not a landing zone. One small node, Free SKU, public API. Destroy it or you pay.

## Layout

```
main.tf / network.tf / aks.tf / acr.tf / keyvault.tf
.github/workflows/terraform.yml   fmt + validate; plan via OIDC when vars exist
docs/oidc.md
k8s/whoami.yaml                   smoke test after the cluster is up
helm/                             kube-prometheus-stack values (install yourself)
```

| Resource | Notes |
| --- | --- |
| VNet `10.40.0.0/16` | AKS subnet `/22` |
| AKS | Azure CNI + network policy, workload identity |
| ACR Basic | kubelet `AcrPull` |
| Key Vault | RBAC, kubelet secrets user |

## Laptop

Azure CLI, Terraform >= 1.6, quota for AKS in the region.

```bash
az login
cp terraform.tfvars.example terraform.tfvars   # subscription_id
terraform init
terraform apply
az aks get-credentials -g <rg> -n <aks>
kubectl apply -f k8s/namespace-apps.yaml -f k8s/whoami.yaml
```

```bash
terraform destroy
```

## CI / OIDC

Push and PRs always run `fmt` + `validate`. That job does not touch Azure.

`terraform plan` runs on `main` (or workflow_dispatch) **after** you set repository variables `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` and a federated credential on the identity. How to mint that identity: [github-oidc-azure](https://github.com/IranRibeiro55/github-oidc-azure). Details: [docs/oidc.md](docs/oidc.md).

Apply stays off CI on purpose.

## License

MIT.
