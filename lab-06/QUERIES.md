# Queries

Asked at https://grizik.tech/obs/vmui/ on 19 December 2026, 12:30 UTC. Each environment has two copies with their own counters, so every query sums over `copy`.

## 1. Error rate by environment

```promql
sum by (env) (rate(app_errors_total{student="anwalv"}[5m]))
  / sum by (env) (rate(app_requests_total{student="anwalv"}[5m]))
```

```
{env="integration"}  0.0022
{env="prod"}         0
```

The error in integration is one 500 I caused on purpose: `/integration/cats?page=abc`.

## 2. p95 latency by environment

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="anwalv"}[5m])))
```

```
{env="integration"}  0.041
{env="prod"}         0.144
```

In seconds. Prod is slower: 41 of its 153 requests took more than 50 ms, in integration 9 of 207.
The exact 144 ms is an estimate, because the bucket there is wide (100 to 500 ms).

## 3. How many real requests did each environment get in the last hour?

Without `/metrics` and `/health`, because machines ask for those.

```promql
sum by (env) (increase(app_requests_total{student="anwalv", route!~"/metrics|/health"}[1h]))
```

```
{env="integration"}  207
{env="prod"}         156
```
