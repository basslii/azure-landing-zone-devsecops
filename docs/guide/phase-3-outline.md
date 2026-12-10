# Phase 3 outline: DevSecOps pipeline (weeks 7–9)

> **For Claude:** before teaching a week, write `docs/guide/phase-3/week-0N-<topic>.md` in the Phase 1 format. Still no real Azure: the deploy workflow is built and documented in week 9 but first runs in Phase 4.

**Gate 3, pipeline ready:** one PR shows scan results in the Security tab, an Infracost cost comment and a signed image; the deploy workflow is ready for credentials.

## Week 7: security scanning (15–21 Feb)

Concepts: SAST, secret scanning, IaC and container scanning, SARIF, the GitHub Security tab, false positive handling.

1. **Gitleaks.** Pre-commit hook plus a CI job. Plant a fake key on a throwaway branch, watch it get caught, then delete the branch.
2. **Semgrep.** Scan the app code (week 8's container app) and Terraform. Upload SARIF.
3. **Trivy config scan** of the Terraform. Compare its findings with Checkov's. Upload SARIF.
4. **Security tab.** Enable code scanning, triage alerts, and dismiss false positives with a reason.
5. **Pipeline design.** Decide which findings block a merge (critical/high) and which only warn. Write it in `docs/pipeline.md`.

## Week 8: supply chain and cost (22–28 Feb)

Concepts: SBOM, image signing, provenance, SLSA basics, FinOps shift-left.

1. **A tiny app** (a Node or Python hello API) plus a multi-stage Dockerfile, non-root user and pinned base image.
2. **Build in CI** and push to GitHub Container Registry (GHCR), which is free for public images.
3. **Trivy image scan**, failing on critical vulnerabilities.
4. **SBOM** with Syft (SPDX or CycloneDX), attached to the image.
5. **Cosign keyless signing** with GitHub OIDC, then a verify step in the pipeline.
6. **Infracost.** Get a free API key, add it as a repo secret, and post a PR comment with the monthly estimate. Toggle `enable_firewall` on a test PR to see the cost jump.

## Week 9: deploy workflow (1–7 Mar)

Concepts: GitHub OIDC federation to Entra ID (no stored secrets), environments and approvals, plan/apply separation, drift.

1. **Learn OIDC.** How GitHub's token is exchanged for an Azure token through a federated credential on an app registration or user-assigned identity. Draw the flow.
2. **`deploy.yml`.** `plan` on PR (posted as a comment), `apply` on merge to `main`, dev first, then prod.
3. **GitHub environments.** `dev` (auto) and `prod` (required reviewer: you). Scope the environment secrets: client ID, tenant ID, subscription ID. These are identifiers, not secrets, but keep them out of code.
4. **Concurrency** so two applies never run at once. Save the plan as an artefact and apply exactly that plan.
5. **Renovate or Dependabot** for providers, Actions and the base image.
6. **`docs/runbook-deploy.md`.** Step-by-step for the Phase 4 first deploy.
7. **Gate 3:** one PR showing all scans, a cost comment and a signed image.
