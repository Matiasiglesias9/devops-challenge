# devops-app Helm Chart

## Overview

This Helm chart deploys the DevOps Challenge application onto a Kubernetes cluster. It includes all production-grade resources: Deployment, Service, Ingress, HPA, NetworkPolicy, PDB, ServiceAccount, ConfigMap, and Secret.

## Prerequisites

- Kubernetes 1.26+
- Helm 3.12+
- An Ingress controller (e.g., ingress-nginx) installed in the cluster
- (Optional) cert-manager for automatic TLS certificates

## Render Templates Locally

```bash
# Default (dev) values
helm template my-release ./k8s/helm/devops-app

# Staging values
helm template my-release ./k8s/helm/devops-app -f ./k8s/helm/devops-app/values-staging.yaml

# Production values
helm template my-release ./k8s/helm/devops-app -f ./k8s/helm/devops-app/values-prod.yaml
```

## Lint the Chart

```bash
helm lint ./k8s/helm/devops-app
helm lint ./k8s/helm/devops-app -f ./k8s/helm/devops-app/values-staging.yaml
helm lint ./k8s/helm/devops-app -f ./k8s/helm/devops-app/values-prod.yaml
```

## Install / Upgrade

```bash
# Dev
helm upgrade --install devops-app ./k8s/helm/devops-app \
  --namespace devops --create-namespace \
  -f ./k8s/helm/devops-app/values.yaml \
  --set image.tag=$(git rev-parse --short HEAD)

# Staging
helm upgrade --install devops-app ./k8s/helm/devops-app \
  --namespace devops-staging --create-namespace \
  -f ./k8s/helm/devops-app/values-staging.yaml \
  --set image.tag=$(git rev-parse --short HEAD)

# Production
helm upgrade --install devops-app ./k8s/helm/devops-app \
  --namespace devops-prod --create-namespace \
  -f ./k8s/helm/devops-app/values-prod.yaml \
  --set image.tag=1.0.0
```

## Configurable Values

| Parameter | Type | Default | Description |
|---|---|---|---|
| `replicaCount` | int | `1` | Number of pod replicas (ignored when HPA is enabled) |
| `image.repository` | string | `devops-challenge-app` | Container image repository |
| `image.tag` | string | `""` (Chart.appVersion) | Container image tag |
| `image.pullPolicy` | string | `IfNotPresent` | Image pull policy |
| `service.type` | string | `ClusterIP` | Kubernetes Service type |
| `service.port` | int | `80` | Service port |
| `service.targetPort` | int | `8000` | Container port the service forwards to |
| `ingress.enabled` | bool | `true` | Enable Ingress resource |
| `ingress.className` | string | `nginx` | Ingress class name |
| `ingress.hosts[].host` | string | `devops-app.dev.local` | Hostname for the Ingress |
| `ingress.tls[].secretName` | string | `devops-app-tls` | TLS secret name |
| `autoscaling.enabled` | bool | `true` | Enable HPA |
| `autoscaling.minReplicas` | int | `1` | HPA minimum replicas |
| `autoscaling.maxReplicas` | int | `3` | HPA maximum replicas |
| `autoscaling.targetCPUUtilizationPercentage` | int | `70` | CPU threshold for scaling |
| `autoscaling.targetMemoryUtilizationPercentage` | int | `80` | Memory threshold for scaling |
| `resources.requests.cpu` | string | `100m` | CPU request |
| `resources.requests.memory` | string | `128Mi` | Memory request |
| `resources.limits.cpu` | string | `250m` | CPU limit |
| `resources.limits.memory` | string | `256Mi` | Memory limit |
| `podDisruptionBudget.enabled` | bool | `true` | Enable PDB |
| `podDisruptionBudget.minAvailable` | int | `1` | Minimum available pods during disruption |
| `networkPolicy.enabled` | bool | `true` | Enable NetworkPolicy |
| `networkPolicy.ingressControllerNamespace` | string | `ingress-nginx` | Namespace of the ingress controller |
| `serviceAccount.create` | bool | `true` | Create a ServiceAccount |
| `serviceAccount.annotations` | map | Workload Identity placeholder | Annotations for the SA |
| `config.*` | map | `APP_NAME`, `LOG_LEVEL` | ConfigMap key-value pairs |
| `secret.*` | map | Placeholder base64 values | Secret key-value pairs (base64) |
| `containerPort` | int | `8000` | Port the application listens on |

## Environment Differentiation

| Parameter | Dev | Staging | Prod |
|---|---|---|---|
| `replicaCount` | 1 | 2 | 3 |
| `resources.limits.cpu` | 250m | 500m | 1000m |
| `resources.limits.memory` | 256Mi | 512Mi | 1Gi |
| `autoscaling.maxReplicas` | 3 | 5 | 10 |
| `ingress.hosts[0].host` | dev.local | staging.example.com | example.com |
| `config.LOG_LEVEL` | debug | info | warning |
| `podDisruptionBudget.minAvailable` | 1 | 1 | 2 |

## Why Helm?

| Criterion | Helm | Kustomize | Raw Manifests |
|---|---|---|---|
| **Parameterization** | First-class via `values.yaml` | Patches / overlays | Manual find & replace |
| **Lifecycle management** | `helm upgrade --install`, rollback, hooks | Requires external tooling | Manual `kubectl apply` |
| **Packaging & sharing** | Chart registries (OCI, ChartMuseum) | Not a packaging format | N/A |
| **Complexity** | Moderate (Go templates) | Low (strategic merge patches) | Lowest |
| **Ecosystem** | Huge library of community charts | Growing | N/A |

**Helm was chosen because:**

1. It provides a single, self-contained package (`Chart.yaml` + templates + values) that can be versioned, shared, and installed with one command.
2. `values.yaml` files per environment make it trivial to differentiate dev / staging / prod without duplicating manifests.
3. Built-in lifecycle management (`helm upgrade`, `helm rollback`, `helm history`) reduces operational burden.
4. Named templates (`_helpers.tpl`) eliminate label/name duplication across all resources, reducing human error.
