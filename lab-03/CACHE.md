# Lab 3 · Caching

Two caches, both in the GitHub Actions cache of this repository:

| cache | where | key |
|---|---|---|
| dependencies (installed packages in `~/.local` + pip downloads) | `actions/cache` in `_build-and-test.yml` (test job) and `_qa.yml` | `deps-<os>-py<version>-<hashFiles(requirements*.txt)>`, fallback `deps-<os>-py<version>-` |
| Docker layers | `cache-from` / `cache-to: type=gha,mode=max` in `_build-and-test.yml` | one `scope` per Python version (`catshop-py3.12`, `catshop-py3.11`) |

## Measurements

Workflow `Lab 03 - CI`, total duration from the run page. All caches were deleted before the cold run.

| run | cache state | total duration | URL |
|---|---|---|---|
| cold | empty, everything downloaded and built | 2m 4s (124 s) | https://github.com/anwalv/my-catshop-labs/actions/runs/48148966457 |
| warm | restored from the cold run | 1m 30s (90 s) | https://github.com/anwalv/my-catshop-labs/actions/runs/48149864905 |

Saved: 34 s per run (27% faster).

## Which cache did the work

| step (Python 3.12) | cold | warm |
|---|---|---|
| `Build image` | 21 s | 6 s |
| whole `Build Docker image` job | 49 s | 22 s |
| `Set up Python and install dependencies` | 16 s | 4 s |
| whole `Test` job | 28 s | 11 s |

Most of the saving is the Docker layer cache: with `mode=max` the builder stage
(`pip install` inside the image) comes back from the cache, so the build only re-tags and pushes.
The dependency cache saves the rest: packages are already installed in `~/.local`,
so `pip install` finds every requirement satisfied.

In the cold run the QA job already hit the dependency cache (1 s install), because the
3.12 test job of the same run had saved it a few seconds earlier.

## Not cached

- The images of the QA stack (`postgres:16-alpine`, `wiremock`): pulling them from the registry
  is about as fast as saving and restoring a tarball through the Actions cache.
- The image under test: QA always pulls it from GHCR by digest on purpose, it must test the
  published bytes, not a copy restored from a cache.
