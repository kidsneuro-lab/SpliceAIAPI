# Pinned uv binary, in its own stage so Dependabot can see and bump it
FROM ghcr.io/astral-sh/uv:0.13.13 AS uv

#################################################################################
# STAGE - BUILD
#################################################################################
FROM python:3.12-slim AS build

COPY --from=uv /uv /bin/uv

# Keeps Python from generating .pyc files in the container
ENV PYTHONDONTWRITEBYTECODE=1
# Turns off buffering for easier container logging
ENV PYTHONUNBUFFERED=1
# Copy packages into the venv rather than hardlinking from the cache mount
ENV UV_LINK_MODE=copy
# Use the image's Python rather than downloading a managed one
ENV UV_PYTHON_DOWNLOADS=never

WORKDIR /app

# Install runtime dependencies first so this layer is only rebuilt when the lockfile changes
COPY pyproject.toml uv.lock ./
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-dev --no-install-project

COPY . /app

ENV PATH="/app/.venv/bin:$PATH"

#################################################################################
# STAGE - TESTS
#################################################################################
FROM build AS tests

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked

#################################################################################
# STAGE - RUNTIME
#################################################################################
FROM python:3.12-slim AS runtime

ENV PYTHONUNBUFFERED=1
ENV PORT=5001
ENV PATH="/app/.venv/bin:$PATH"

WORKDIR /app
COPY --from=build /app /app

CMD ["sh", "-c", "uvicorn spliceai_api.app:app --host 0.0.0.0 --port $PORT --root-path /spliceai/api/v1"]
