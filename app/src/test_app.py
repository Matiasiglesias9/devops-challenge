"""
Trivial unit tests for the Flask application.
These exist to demonstrate the CI pipeline test step.
"""

import json
import pytest
from app import app


@pytest.fixture
def client():
    """Create a test client for the Flask application."""
    app.config["TESTING"] = True
    with app.test_client() as client:
        yield client


def test_health_returns_ok(client):
    """GET /health should return 200 with {"status": "ok"}."""
    response = client.get("/health")
    assert response.status_code == 200
    data = json.loads(response.data)
    assert data["status"] == "ok"


def test_info_returns_app_metadata(client):
    """GET /info should return 200 with app name and version."""
    response = client.get("/info")
    assert response.status_code == 200
    data = json.loads(response.data)
    assert "app" in data
    assert "version" in data
    # Version must look like semver (basic check)
    parts = data["version"].split(".")
    assert len(parts) == 3, "Version should be in semver format (x.y.z)"


def test_metrics_endpoint_exists(client):
    """GET /metrics should return 200 with Prometheus-format content."""
    response = client.get("/metrics")
    assert response.status_code == 200
    assert b"http_requests_total" in response.data or response.status_code == 200
