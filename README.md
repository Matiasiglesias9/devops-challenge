# DevOps Challenge

> Complete DevOps ecosystem for a minimal web application — CI/CD, IaC, containerization, orchestration, observability, and scripting — all as code in a single repository.

---

## Repository Structure

```
devops-challenge/
├── .github/
│   ├── workflows/
│   │   ├── ci.yml                 # CI pipeline (lint, test, build, scan, terraform)
│   │   ├── cd.yml                 # CD pipeline (dev → staging → prod with gates)
│   │   └── reusable-docker.yml    # Reusable workflow for Docker build + scan
│   └── PIPELINE.md               # Pipeline diagram & design document
│
├── app/                           # Phase 1 – Application & Containerization
│   ├── src/
│   │   ├── app.py                 # Flask API (/health, /info, /metrics)
│   │   ├── test_app.py            # Unit tests
│   │   └── requirements.txt
│   ├── Dockerfile                 # Multi-stage, non-root, HEALTHCHECK
│   ├── docker-compose.yml         # App + Prometheus + Grafana
│   ├── prometheus/
│   ├── grafana/provisioning/
│   └── README.md
│
├── infra/                         # Phase 2 – Infrastructure as Code
│   ├── modules/
│   │   ├── networking/            # VNet + subnets
│   │   ├── aks/                   # AKS cluster + IAM
│   │   ├── acr/                   # Azure Container Registry
│   │   └── keyvault/              # Azure Key Vault
│   ├── environments/
│   │   └── dev/                   # Root module (main, variables, outputs, backend)
│   ├── DESIGN.md                  # Architecture decisions
│   └── README.md
│
├── k8s/                           # Phase 4 – Kubernetes / Helm
│   └── helm/devops-app/
│       ├── Chart.yaml
│       ├── values.yaml            # Dev defaults
│       ├── values-staging.yaml
│       ├── values-prod.yaml
│       ├── templates/             # All K8s resources
│       └── README.md
│
├── scripts/                       # Phase 5 – Scripting & Automation
│   ├── log-analyzer/
│   │   ├── log_analyzer.py
│   │   ├── sample.log
│   │   └── README.md
│   └── deploy-verifier/
│       ├── deploy_verifier.py
│       └── README.md
│
├── .gitignore
└── README.md                      # ← You are here
```

## Quick Navigation

| Phase | What | Directory | Key Files |
|-------|------|-----------|-----------|
| **1** | Application & Containerization | `app/` | `Dockerfile`, `docker-compose.yml` |
| **2** | Infrastructure as Code | `infra/` | `modules/`, `environments/dev/`, `DESIGN.md` |
| **3** | CI/CD Pipeline | `.github/` | `ci.yml`, `cd.yml`, `PIPELINE.md` |
| **4** | Kubernetes (Helm) | `k8s/helm/devops-app/` | `Chart.yaml`, `values*.yaml`, `templates/` |
| **5** | Scripts | `scripts/` | `log_analyzer.py`, `deploy_verifier.py` |

## Getting Started

### 1. Run the app locally (Docker)

```bash
cd app/
docker compose up --build
```

- App → http://localhost:8000
- Prometheus → http://localhost:9090
- Grafana → http://localhost:3000 (admin / admin)

### 2. Validate Terraform

```bash
cd infra/environments/dev/
terraform init -backend=false
terraform validate
terraform fmt -check -recursive ../../
```

### 3. Lint the Helm chart

```bash
helm lint k8s/helm/devops-app/
helm template test k8s/helm/devops-app/
helm template test k8s/helm/devops-app/ -f k8s/helm/devops-app/values-staging.yaml
helm template test k8s/helm/devops-app/ -f k8s/helm/devops-app/values-prod.yaml
```

### 4. Run the scripts

```bash
# Log analyzer
python scripts/log-analyzer/log_analyzer.py scripts/log-analyzer/sample.log
python scripts/log-analyzer/log_analyzer.py scripts/log-analyzer/sample.log --format json

# Deployment verifier
python scripts/deploy-verifier/deploy_verifier.py --url http://localhost:8000/health
```

## Design Decisions

Each phase documents its decisions inline:

- **Dockerfile base image**: `python:3.12-slim` — see `app/README.md`
- **Terraform module structure**: see `infra/DESIGN.md`
- **Pipeline gating strategy**: see `.github/PIPELINE.md`
- **Helm vs Kustomize**: see `k8s/helm/devops-app/README.md`
