# Azure landing zone with DevSecOps

A hub-spoke Azure landing zone built with Terraform. Every change goes through a DevSecOps pipeline: tests, policy as code, security scans, a cost estimate and image signing must all pass before anything is applied.

> Status: **in progress**. This is a learning and portfolio project. See [docs/progress.md](docs/progress.md).

## What this repo demonstrates

- Reusable, tested Terraform modules (`terraform test` with mock providers, no cloud needed)
- Policy as code: insecure or untagged infrastructure fails the pull request
- A security pipeline: Semgrep, Gitleaks, Trivy, Checkov, SBOM, Cosign signing
- A cost estimate on every pull request (Infracost)
- Keyless deploys to Azure with GitHub OIDC and a manual approval for prod
- Architecture decisions recorded as ADRs

## Layout

```
modules/        reusable Terraform modules
envs/dev        dev environment composition
envs/prod       prod environment composition
policy/         OPA/Conftest rules (Phase 2)
docs/adr/       architecture decision records
docs/guide/     step-by-step learning guide
.github/        CI workflows (added in week 3)
```

## Learning guide

Start at [docs/guide/README.md](docs/guide/README.md).

<!-- Week 12: replace this section with the architecture diagram, a "run it yourself" guide, the pipeline stages and the cost figures. -->
