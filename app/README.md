# Application – Phase 1

## Overview

A minimal Python / Flask web application that exposes:

| Endpoint      | Method | Response                                      |
|---------------|--------|-----------------------------------------------|
| `/`           | GET    | Welcome message + list of available endpoints |
| `/health`     | GET    | `{"status": "ok"}`                            |
| `/info`       | GET    | `{"app": "<name>", "version": "<semver>"}`    |
| `/metrics`    | GET    | Prometheus-format metrics                     |

## Quick Start

### Prerequisites

- Docker & Docker Compose v2+

### Build & Run (local stack)

```bash
cd app/
docker compose up --build
```

| Service    | URL                          | Credentials   |
|------------|------------------------------|---------------|
| App        | http://localhost:8000        | –             |
| Prometheus | http://localhost:9090        | –             |
| Grafana    | http://localhost:3000        | admin / admin |

### Run Tests Locally

```bash
cd app/src/
pip install -r requirements.txt
pytest test_app.py -v
```

## Dockerfile Decisions

| Decision             | Rationale                                                                                      |
|----------------------|------------------------------------------------------------------------------------------------|
| **Multi-stage build**| Compile dependencies in a `builder` stage; only the virtualenv is copied to the final image.   |
| **python:3.12-slim** | Debian-based slim image (~130 MB). Alpine would be smaller but uses musl libc which can cause  |
|                      | subtle bugs with certain Python C extensions. Distroless lacks a shell, making debugging hard. |
| **Non-root user**    | The container runs as `appuser` (UID 1001) to follow the principle of least privilege.         |
| **HEALTHCHECK**      | Built-in Docker health check hits `/health` every 30 s so orchestrators can detect failures.   |
| **Gunicorn**         | Production-grade WSGI server with 4 workers (tunable via `WEB_CONCURRENCY`).                   |

## Observability Stack

- **Prometheus** scrapes `/metrics` every 15 s (see `prometheus/prometheus.yml`).
- **Grafana** datasource is auto-provisioned via config files in `grafana/provisioning/` — no manual UI setup required.
- A pre-built dashboard (`app-dashboard.json`) shows request rate, p95 latency, and total request count.
