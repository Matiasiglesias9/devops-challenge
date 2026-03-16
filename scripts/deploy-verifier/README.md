# Deployment Verifier

## Overview

A Python script that verifies a deployment is healthy by hitting the `/health` endpoint with **exponential backoff** retries. Designed to be used as a **post-deployment step** in CI/CD pipelines.

## Usage

```bash
# Default: http://localhost:8000/health, 5 retries
python deploy_verifier.py

# Custom URL and retries
python deploy_verifier.py --url https://staging.example.com/health --max-retries 10

# Via environment variables (useful in CI/CD)
export HEALTH_CHECK_URL=https://dev.example.com/health
export MAX_RETRIES=8
python deploy_verifier.py

# Help
python deploy_verifier.py --help
```

## Exit Codes

| Code | Meaning |
|------|---------|
| `0`  | Health check passed — deployment is healthy |
| `1`  | All retries exhausted — deployment is unhealthy |

## CI/CD Integration

In a GitHub Actions workflow:

```yaml
- name: Verify deployment
  run: |
    python scripts/deploy-verifier/deploy_verifier.py \
      --url https://dev.example.com/health \
      --max-retries 10 \
      --initial-delay 5
```

The script exits with code 1 on failure, which will fail the pipeline step.

## How It Works

1. Sends a `GET` request to the health URL.
2. Expects a `200` response with JSON body `{"status": "ok"}`.
3. If unhealthy, waits with **exponential backoff** (2s → 4s → 8s → 16s → …) and retries.
4. Each attempt is logged with a UTC timestamp.
5. After all retries are exhausted, exits with code 1.

## Requirements

- Python 3.10+ (no external dependencies — uses only `urllib`)
