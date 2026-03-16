# Infrastructure Design Document

## Module Structure

```
infra/
├── modules/
│   ├── networking/    # VNet + subnets
│   ├── aks/           # AKS cluster + node pools + IAM bindings
│   ├── acr/           # Azure Container Registry
│   └── keyvault/      # Azure Key Vault
└── environments/
    └── dev/           # Root module that composes everything
```

### Why This Structure?

1. **Separation of concerns** – Each module owns a single Azure service, making it easy to understand, test, and reuse independently.
2. **Composability** – The root module (`environments/dev/main.tf`) composes modules like building blocks. Adding a new environment (staging, prod) means creating a new root folder that references the same modules with different variable values.
3. **Minimal blast radius** – Changes to one module (e.g., adding a subnet) don't affect unrelated resources. Reviewers can scope their attention to the changed module.
4. **Key Vault as a separate module** – Although it could be folded into AKS, keeping it independent allows other services (Function Apps, App Services) to share the same vault.

### Trade-off: Flat Modules vs Nested Modules

I chose **flat, single-level modules** instead of deeply nested sub-modules. Deep nesting makes Terraform state paths longer and harder to debug. For a project of this size, flat modules strike the right balance between reuse and simplicity.

---

## State Management Across Environments

### Strategy: One State File Per Environment

Each environment (`dev`, `staging`, `prod`) has its own `backend.tf` pointing to a separate state file inside the same Azure Storage Account:

```
storage_account: stterraformstate
├── container: tfstate
│   ├── dev/terraform.tfstate
│   ├── staging/terraform.tfstate
│   └── prod/terraform.tfstate
```

### Why?

- **Isolation** – A bad `terraform apply` in dev can never corrupt the prod state.
- **Independent locks** – Teams can plan/apply to dev and staging in parallel without lock contention.
- **Simple promotion path** – Promote by running `terraform apply` in the next environment folder with different `tfvars`.

### Alternatives Considered

| Approach | Pros | Cons |
|---|---|---|
| **Workspaces** | Single backend config | State files share the same storage container; easy to accidentally target wrong workspace. |
| **Terragrunt** | DRY env configs, dependency orchestration | Extra tooling dependency; overkill for ≤3 environments. |
| **Separate state per module** | Smallest blast radius | Complex `terraform_remote_state` data source wiring; slower plan cycles. |

---

## Secrets Management

### Within Terraform

- **Sensitive variables** – `tenant_id` and any secret inputs are marked `sensitive = true` so Terraform redacts them from CLI output and logs.
- **No secrets in code** – `terraform.tfvars` is gitignored; only `terraform.tfvars.example` (with placeholder values) is committed.
- **CI/CD integration** – In a real pipeline, secrets are injected via GitHub Actions secrets → environment variables (`TF_VAR_tenant_id`), never stored in the repo.

### At Runtime (Application Secrets)

- **Key Vault + Workload Identity** – AKS pods use Azure Workload Identity to request secrets from Key Vault at runtime. No static credentials are stored in Kubernetes Secrets.
- **RBAC-based access** – The Key Vault module enables `enable_rbac_authorization = true`, so access is governed by Azure IAM roles (`Key Vault Secrets User`) rather than legacy access policies. This integrates cleanly with Terraform-managed role assignments.
- **Purge protection** – Enabled by default to prevent accidental permanent deletion of secrets.

---

## Other Decisions & Trade-offs

| Decision | Rationale |
|---|---|
| **AzureRM provider ~> 3.100** | Pinned to a minor range for stability; major version bumps are explicit. |
| **SystemAssigned identity for AKS** | Simpler than UserAssigned; Azure manages the lifecycle automatically. |
| **`azure` network plugin** | Azure CNI gives pods first-class VNet IPs (required for Network Policies and better performance). Kubenet is simpler but has limitations with large clusters. |
| **Workload Identity enabled** | Future-proof approach replacing the deprecated AAD Pod Identity. |
| **ACR admin disabled** | Admin credentials are a security anti-pattern; AKS uses managed identity + AcrPull role instead. |
| **`only_critical_addons_enabled` on system pool** | Prevents user workloads from landing on system nodes, improving cluster stability. |
