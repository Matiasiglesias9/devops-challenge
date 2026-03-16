# Infrastructure as Code – Phase 2

## Overview

Terraform code that **defines** (but never applies) the following Azure resources:

| Resource | Module |
|---|---|
| Resource Group | Root (`main.tf`) |
| Virtual Network + 2 subnets | `modules/networking` |
| AKS cluster (system + user node pool) | `modules/aks` |
| Azure Container Registry | `modules/acr` |
| Azure Key Vault | `modules/keyvault` |
| IAM role assignments (AKS → ACR, AKS → KV) | `modules/aks` |

## Quick Start

```bash
cd infra/environments/dev/

# Initialize (downloads providers — does NOT deploy anything)
terraform init

# Validate syntax & configuration
terraform validate

# Check formatting
terraform fmt -check -recursive

# Preview what would be created (requires Azure credentials)
terraform plan -var-file=terraform.tfvars
```

> **Note:** This code is designed to pass `terraform validate` and `terraform fmt -check` without errors. A real `terraform plan` requires valid Azure credentials and a tenant ID.

## Environment Parameterization

Copy `terraform.tfvars.example` → `terraform.tfvars` and adjust values per environment:

| Variable | Dev | Staging | Prod |
|---|---|---|---|
| `environment` | `dev` | `staging` | `prod` |
| `system_node_pool_count` | 2 | 2 | 3 |
| `user_node_pool_max_count` | 3 | 5 | 10 |
| `acr_sku` | Standard | Standard | Premium |

See [DESIGN.md](DESIGN.md) for detailed architecture decisions.
