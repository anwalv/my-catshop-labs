# Promotion

| | |
|---|---|
| image | `ghcr.io/anwalv/catshop-lab-05@sha256:b4d1dc51b6a03aa6e9aa5741c5b088c796388b0f9ce39b95e4716355ac4e7fa9` |
| integration | https://grizik.tech/anwalv/integration/ready, [deployment](https://github.com/anwalv/my-catshop-labs/actions/runs/50417607231/job/155560007432) |
| prod | https://grizik.tech/anwalv/prod/ready, [deployment](https://github.com/anwalv/my-catshop-labs/actions/runs/50417607231/job/155560407194) |
| run | https://github.com/anwalv/my-catshop-labs/actions/runs/50417607231 |

One job built the image, `resolve` pinned it by digest, and both environments were given that digest.
Prod started after integration had answered with it and I had approved the deployment.
