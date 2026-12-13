"""Small, container-ready service used by the ECS platform example."""

from __future__ import annotations

import os
import time
from datetime import UTC, datetime

from fastapi import FastAPI

STARTED_AT = time.monotonic()
BUILD_SHA = os.getenv("RELEASE_SHA", "local")
app = FastAPI(title="Fargate Platform Demo", version="1.0.0")


@app.get("/", tags=["service"])
def home() -> dict[str, str | int]:
    return {
        "service": "fargate-platform-demo",
        "status": "running",
        "release": BUILD_SHA,
        "uptime_seconds": int(time.monotonic() - STARTED_AT),
        "timestamp": datetime.now(UTC).isoformat(),
    }


@app.get("/health", tags=["health"])
def health() -> dict[str, str]:
    return {"status": "healthy"}


@app.get("/ready", tags=["health"])
def ready() -> dict[str, str]:
    return {"status": "ready"}
