# Phase 4 outline: Azure sprint and packaging (weeks 10–12)

> **For Claude:** before teaching a week, write `docs/guide/phase-4/week-NN-<topic>.md` in the Phase 1 format. This is the first time real money is involved: confirm the budget alert exists before any `apply`, and remind Basslii to destroy what isn't needed at the end of every session.

**Gate 4, repo published:** README with diagram, at least 5 ADRs, demo video, Well-Architected review, and all Azure resources destroyed.

## Week 10: local dry run (8–14 Mar, Hari Raya Aidilfitri expected around this week, so keep it light)

1. Rerun every test and scan from a clean clone.
2. Walk through `docs/runbook-deploy.md` line by line and fix the gaps.
3. Write the demo script: bad PR blocked → fix → cost comment → deploy dev → approve prod → teardown.
4. Install the Azure CLI (`az`) and learn `az login`, `az account show`, `az group list`.

## Week 11: deploy (15–21 Mar), open the free account on Monday 15 March

1. **Sign up** for the Azure free account using a personal Microsoft account, never a work one. Keep the spending limit on.
2. **Budget:** USD 50, with alerts at 50%, 80% and 100%, before anything else.
3. **Bootstrap** (`bootstrap/` folder, applied once from your laptop): a state storage account with versioning and soft delete, a container per environment, and Entra ID auth.
4. **OIDC identity:** an app registration or user-assigned identity, federated credentials for the `dev` and `prod` environments, and least-privilege role assignments (Contributor on the target subscription for now; note in an ADR how you'd scope it down).
5. **Backend config** in `envs/*` and migrate state (`terraform init -migrate-state`).
6. **Deploy dev** through the pipeline. Verify in the portal: resource names, tags, private endpoints, diagnostics.
7. **Deploy prod** with the approval gate.
8. **Nightly teardown** of dev (`destroy` workflow or a manual run).
9. **ADR-004:** OIDC vs service principal secrets. **ADR-005:** the subscription and management group layout you'd use at enterprise scale.

## Week 12: record, measure, destroy, publish (22–28 Mar)

1. Record the 3–5 minute demo video.
2. Take screenshots: pipeline run, Security tab, cost comment, portal resource view.
3. **Actual cost:** read Cost Management and compare it with the Infracost estimate.
4. **Well-Architected review:** score the deployment against the five pillars in `docs/waf-review.md`, with honest gaps and what you'd do next.
5. **Destroy everything** (prod, dev, then bootstrap last), and confirm the portal is empty.
6. **README rewrite:** diagram, what it proves, a 10-minute run-it-yourself guide, pipeline stages, cost, links to ADRs and the video.
7. **Blog posts:** "Policy as code that blocks a bad Terraform PR" and "Signing container images with Cosign in GitHub Actions". Post on LinkedIn and dev.to.
8. **Gate 4.** Then pin the repo on your GitHub profile.
