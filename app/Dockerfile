# ===========================================================================
# Stage 1 – Build dependencies
# ===========================================================================
# We use a full Python image to install compiled dependencies, then copy only
# the virtualenv into the final slim image.  This keeps the production image
# small while still being able to compile C-extension wheels if needed.
# ---------------------------------------------------------------------------
FROM python:3.12-slim AS builder

WORKDIR /build

# Install build-time OS packages (only if a wheel needs compilation)
RUN apt-get update && \
    apt-get install -y --no-install-recommends gcc && \
    rm -rf /var/lib/apt/lists/*

COPY src/requirements.txt .

# Install Python deps into a virtualenv so we can copy the entire folder
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# ===========================================================================
# Stage 2 – Production image
# ===========================================================================
# python:3.12-slim is based on Debian Bookworm and weighs ~130 MB.
# It is a good balance between image size and compatibility:
#   • Alpine would be smaller (~50 MB) but uses musl libc, which can cause
#     subtle runtime bugs with some Python C extensions (e.g., numpy, grpc).
#   • Distroless is even smaller but harder to debug (no shell) and less
#     widely adopted for Python workloads.
# ---------------------------------------------------------------------------
FROM python:3.12-slim AS production

# Metadata labels
LABEL maintainer="devops-challenge" \
      description="Minimal Flask API for DevOps challenge" \
      version="1.0.0"

# Create a non-root user
RUN groupadd --gid 1001 appuser && \
    useradd  --uid 1001 --gid appuser --shell /bin/false --create-home appuser

WORKDIR /home/appuser/app

# Copy virtualenv from the builder stage
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Copy application source
COPY src/ .

# Switch to non-root user
USER appuser

# Expose the application port
EXPOSE 8000

# Healthcheck – Docker will mark the container as unhealthy if this fails
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')" || exit 1

# Run with gunicorn (production WSGI server)
# • 4 workers is a sensible default; tune with $WEB_CONCURRENCY if needed.
# • Bind to 0.0.0.0 so the container is reachable from outside.
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "4", "--access-logfile", "-", "app:app"]
