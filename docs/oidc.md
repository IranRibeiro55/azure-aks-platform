# GitHub Actions → Azure (OIDC)

No client secret. GitHub mints a short-lived token, Entra trusts the repo, Azure CLI / Terraform run as a user-assigned identity.

The identity itself lives in [github-oidc-azure](https://github.com/IranRibeiro55/github-oidc-azure). This repo only **consumes** it.

## Repo variables (not secrets)

GitHub → this repository → Settings → Secrets and variables → Actions → **Variables**:

| Name | Value |
| --- | --- |
| `AZURE_CLIENT_ID` | app / UAMI client id |
| `AZURE_TENANT_ID` | tenant |
| `AZURE_SUBSCRIPTION_ID` | subscription |

Client id is not a password. Still don't put it in the Terraform files.

## Federated subject

Must match the job:

```
repo:IranRibeiro55/azure-aks-platform:ref:refs/heads/main
```

If you use an environment named `azure-lab`:

```
repo:IranRibeiro55/azure-aks-platform:environment:azure-lab
```

Wrong subject = `AADSTS70021`. That is almost always the subject string, not Terraform.

## What CI does

- Every push/PR: `fmt` + `validate` (no Azure).
- `workflow_dispatch` or push to `main` **and** the three variables exist: `az login` via OIDC, then `terraform plan`.
- Apply is still manual on a laptop. I do not auto-apply a public lab.

## Local check that OIDC is not required

```bash
terraform init -backend=false
terraform validate
```
