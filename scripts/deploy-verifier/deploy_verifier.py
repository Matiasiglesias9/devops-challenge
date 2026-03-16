#!/usr/bin/env python3
"""
Deployment Verifier
===================
Verifies that a deployment is healthy by hitting the /health endpoint
with exponential backoff retries.

Usage:
  python deploy_verifier.py --url http://localhost:8000/health
  python deploy_verifier.py --url http://localhost:8000/health --max-retries 10 --initial-delay 2

Environment variables (can substitute CLI args):
  HEALTH_CHECK_URL   – URL to check
  MAX_RETRIES        – Maximum number of retries (default: 5)

Exit codes:
  0 – Health check passed
  1 – All retries exhausted, deployment is unhealthy
"""

import argparse
import json
import os
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
def timestamp() -> str:
    """Return the current UTC timestamp in ISO-8601 format."""
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%fZ")


def log(message: str) -> None:
    """Print a timestamped log message to stderr."""
    print(f"[{timestamp()}] {message}", file=sys.stderr)


def check_health(url: str, timeout: int = 5) -> tuple[bool, str]:
    """
    Hit the health endpoint and return (is_healthy, detail_message).

    A healthy response is a 200 status with a JSON body containing
    {"status": "ok"} (case-insensitive).
    """
    try:
        req = urllib.request.Request(url, method="GET")
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            status_code = resp.status
            body = resp.read().decode("utf-8")
    except urllib.error.HTTPError as e:
        return False, f"HTTP {e.code}: {e.reason}"
    except urllib.error.URLError as e:
        return False, f"Connection error: {e.reason}"
    except Exception as e:
        return False, f"Unexpected error: {e}"

    if status_code != 200:
        return False, f"HTTP {status_code}"

    # Try to parse as JSON and look for {"status": "ok"}
    try:
        data = json.loads(body)
        if isinstance(data, dict) and data.get("status", "").lower() == "ok":
            return True, "healthy"
    except (json.JSONDecodeError, AttributeError):
        pass

    return False, f"Unexpected response body: {body[:200]}"


# ---------------------------------------------------------------------------
# Retry loop with exponential backoff
# ---------------------------------------------------------------------------
def verify_deployment(url: str, max_retries: int, initial_delay: float) -> bool:
    """
    Try to reach the health endpoint up to *max_retries* times with
    exponential backoff starting at *initial_delay* seconds.

    Returns True if healthy, False if all retries exhausted.
    """
    delay = initial_delay

    for attempt in range(1, max_retries + 1):
        log(f"Attempt {attempt}/{max_retries} – GET {url}")
        healthy, detail = check_health(url)

        if healthy:
            log(f"✅ Health check PASSED ({detail})")
            return True

        log(f"❌ Health check FAILED: {detail}")

        if attempt < max_retries:
            log(f"   Retrying in {delay:.1f}s (exponential backoff)…")
            time.sleep(delay)
            delay *= 2  # exponential backoff

    log(f"🚨 All {max_retries} attempts exhausted. Deployment is UNHEALTHY.")
    return False


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------
def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description=(
            "Verify a deployment is healthy by hitting the /health endpoint "
            "with exponential backoff retries."
        ),
    )
    parser.add_argument(
        "--url",
        default=os.environ.get("HEALTH_CHECK_URL", "http://localhost:8000/health"),
        help="Health endpoint URL (default: $HEALTH_CHECK_URL or http://localhost:8000/health).",
    )
    parser.add_argument(
        "--max-retries",
        type=int,
        default=int(os.environ.get("MAX_RETRIES", "5")),
        help="Maximum number of retries (default: $MAX_RETRIES or 5).",
    )
    parser.add_argument(
        "--initial-delay",
        type=float,
        default=2.0,
        help="Initial delay in seconds before the first retry (default: 2).",
    )
    return parser


def main() -> int:
    parser = build_parser()
    args = parser.parse_args()

    log(f"Starting deployment verification for {args.url}")
    log(f"Max retries: {args.max_retries}, Initial delay: {args.initial_delay}s")

    success = verify_deployment(args.url, args.max_retries, args.initial_delay)
    return 0 if success else 1


if __name__ == "__main__":
    sys.exit(main())
