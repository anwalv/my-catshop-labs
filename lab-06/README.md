# Catshop: how it runs

One Flask application runs in two environments on the course server:

- integration: https://grizik.tech/anwalv/integration/ready
- prod: https://grizik.tech/anwalv/prod/ready

## From a commit to prod

A push to `main` that changes `lab-05/` starts [`lab-05.yml`](../.github/workflows/lab-05.yml):

1. build one image and push it to GHCR
2. pin it by digest
3. apply the front door
4. apply integration and check that it answers with this digest
5. wait for a person to approve prod
6. apply prod with the same digest and check it too

A pull request only shows the plans for the front door and integration.

## Where things are

| | |
|---|---|
| `lab-05/app/` | the application and its Dockerfile |
| `lab-05/edge/` | front door: nginx with the only published port |
| `lab-05/modules/stack/` | one environment: network, database, two copies, proxy |
| `lab-05/envs/` | integration and prod, each with its own Terraform state |
| `lab-05/PROMOTION.md` | the first promotion to prod |
| `lab-06/QUERIES.md` | what the metrics say |

State is on the course server, locked during a run, and never committed.
`DB_PASSWORD` and `APP_SECRET` are secrets of each GitHub Environment, with different values.

## Metrics and logs

- Each copy has its own `/metrics`, for example `/integration/metrics/0`. The course platform reads them on the server. From the internet they answer 403.
- Logs are JSON on stdout. All lines of one request have the same `request_id`.
