# Development

Dependencies are managed with [uv](https://docs.astral.sh/uv/). `pyproject.toml` declares only the
top-level packages. `uv.lock` pins every package (including transitive ones) to an exact version and
is committed to the repository.

## Prerequisites

- Python 3.12
- uv 0.11.26 (the version pinned in the Dockerfile, devcontainer and CI)

## Set up

```sh
uv sync
```

This creates `.venv` with the runtime dependencies plus the `dev` group (pytest, pytest-env, httpx).
To install runtime dependencies only, use `uv sync --no-dev`.

## Run the tests

The tests read the small chr21 reference files from `hg_ref/`. Copy them in first:

```sh
./copy_small_fasta.sh
uv run pytest
```

`pytest.ini` sets the environment variables the tests need.

To run the system tests in Docker, as CI does:

```sh
./run-system-tests.sh
```

CI builds the `system-tests` image itself with a build cache and sets `SKIP_BUILD=1` so the script reuses it. CI also smoke tests the `runtime` image (see `.github/workflows/tests.yaml`), which needs `ENSEMBL_TIMEOUT` set because `pytest.ini` doesn't apply there.

## Run the API locally

```sh
GRCH37_FASTA=hg_ref/chr21_grch37.fa.gz \
GRCH38_FASTA=hg_ref/chr21_grch38.fa.gz \
ENSEMBL_TIMEOUT=120 \
uv run uvicorn spliceai_api.app:app --port 5001
```

## Managing dependencies

| Task | Command |
| --- | --- |
| Add a runtime dependency | `uv add <package>` |
| Add a dev dependency | `uv add --dev <package>` |
| Remove a dependency | `uv remove <package>` |
| Upgrade everything within the constraints | `uv lock --upgrade` |
| Upgrade one package | `uv lock --upgrade-package <package>` |

Always commit `pyproject.toml` and `uv.lock` together. CI runs `uv lock --check` and fails if the
lockfile is out of sync.

If a package has to be capped, add a comment next to it in `pyproject.toml` explaining why. Current
caps:

- `numpy<2.3`: spliceai 1.3.1 uses `np.fromstring` in binary mode, which numpy 2.3 removed.
- `setuptools<82`: spliceai 1.3.1 imports `pkg_resources`, which setuptools 82 removed.

## Devcontainer

`.devcontainer/devcontainer.json` uses the Python 3.12 bookworm image, installs the pinned uv version
and runs `uv sync --locked` on creation. VS Code is pointed at `.venv/bin/python`.
