# Lab 3 · Caching

Two caches, both in the GitHub Actions cache of this repository:

| cache | where | key |
|---|---|---|
| dependencies (installed packages in `~/.local` + pip downloads) | `actions/cache` in `_build-and-test.yml` (test job) and `_qa.yml` | `deps-<os>-py<version>-<hashFiles(requirements*.txt)>`, fallback `deps-<os>-py<version>-` |
| Docker layers | `cache-from` / `cache-to: type=gha,mode=max` in `_build-and-test.yml` | one `scope` per Python version (`catshop-py3.12`, `catshop-py3.11`) |

## Measurements

Workflow `Lab 03 - CI`, total duration from the run page.

| run | cache state | total duration | URL |
|---|---|---|---|
| cold | empty, everything downloaded and built | `TODO`  | TODO |
| warm | restored from the cold run | `TODO` | TODO |

Saved: `TODO` (`TODO`% faster).

## Which cache did the work

TODO: compare the `Build Docker image` step in both runs (layers `CACHED` in the warm one)
and the `Install test dependencies` step (pip says `Using cached ...`).

## Not cached

TODO
