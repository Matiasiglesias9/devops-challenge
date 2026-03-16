# CI/CD Pipeline Design

## Pipeline Diagram

```mermaid
flowchart TD
    subgraph Trigger
        A[Push to main / PR]
    end

    subgraph CI["CI Pipeline"]
        B[Lint<br/>flake8]
        C[Unit Tests<br/>pytest]
        D[Docker Build & Scan<br/>Buildx + Trivy]
        E[Terraform Validate<br/>fmt + validate + mock plan]
    end

    subgraph CD["CD Pipeline — triggered after CI succeeds on main"]
        F[Deploy → Dev<br/>🟢 Auto-deploy]
        G[Deploy → Staging<br/>🟡 Manual approval<br/>1 reviewer]
        H[Deploy → Prod<br/>🔴 Manual approval<br/>2 reviewers]
    end

    A --> B
    B --> C
    C --> D
    C --> E
    D --> CI_DONE{CI Complete}
    E --> CI_DONE

    CI_DONE -->|main branch<br/>CI success| F
    F --> G
    G -->|Approved| H
```

## Trigger Rules

| Event | CI | CD |
|---|---|---|
| Push to `main` | ✅ | ✅ (after CI passes) |
| Pull Request to `main` | ✅ | ❌ |
| Manual dispatch | ❌ (could be added) | ❌ |

## CI Stages

| Stage | Tool | Failure Behavior |
|---|---|---|
| **Lint** | `flake8` | Blocks pipeline |
| **Unit Tests** | `pytest` | Blocks pipeline |
| **Docker Build & Scan** | `docker buildx` + Trivy | CRITICAL/HIGH CVEs fail the build |
| **Terraform Validate** | `terraform fmt -check` + `terraform validate` | Blocks pipeline |
| **Terraform Plan (mock)** | Echo-based simulation | Informational only |

## CD Stages & Gating

| Environment | Gating | Mechanism |
|---|---|---|
| **Dev** | Automatic | No approval required; deploys immediately after CI |
| **Staging** | Manual approval (1 reviewer) | GitHub Environment protection rules |
| **Production** | Manual approval (2 reviewers) | GitHub Environment protection rules with 2 required reviewers |

### How Environment Gating Works

GitHub Actions **Environments** support protection rules configured in repo settings:

1. Navigate to **Settings → Environments**.
2. Create `dev`, `staging`, and `production` environments.
3. For `staging`: add 1 required reviewer.
4. For `production`: add 2 required reviewers (implements the "second reviewer" concept).

When a CD job references `environment: staging`, GitHub pauses the workflow and sends a review request to the configured reviewers. The job proceeds only after approval.

## Reusable Workflow

The **Docker Build & Scan** step is extracted into `.github/workflows/reusable-docker.yml` as a **reusable workflow** (`workflow_call`). This allows:

- The CI pipeline to call it with `push: false` (build + scan only).
- A future release pipeline to call it with `push: true` (build + scan + push to registry).
- Consistent tagging logic (Git SHA + `latest`) across all consumers.

## Image Tagging Strategy

Every Docker image is tagged with:

| Tag | Purpose |
|---|---|
| `<git-sha>` | Immutable, traceable to exact commit |
| `latest` | Convenience tag for local dev; **not used in production deployments** |

Production deployments always reference the SHA tag to ensure reproducibility.
