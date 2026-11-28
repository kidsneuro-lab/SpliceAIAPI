#!/bin/sh
set -e

# CI builds the system-tests image itself (with a build cache) and sets SKIP_BUILD=1
if [ -z "$SKIP_BUILD" ]; then
  docker compose -f docker-compose-system-tests.yml build
fi
docker compose -f docker-compose-system-tests.yml up --no-build --no-log-prefix --remove-orphans --force-recreate --abort-on-container-exit --exit-code-from system-tests
