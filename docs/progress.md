# Progress

Tick each step when its **Check** passes. Each phase ends at a **gate**: don't start the next phase until the gate passes.

Schedule: Monday 4 January to Sunday 28 March 2027, about 6–8 hours a week.

## Phase 1: Terraform foundations (weeks 1–3, 4–24 Jan)

### Week 1: tools and repo ([guide](guide/phase-1/week-01-setup.md))
- [x] 1.1 Install the toolchain
- [x] 1.2 Create the GitHub repo and push this scaffold
- [x] 1.3 First Terraform run: init, validate, plan with no cloud
- [x] 1.4 Pin Terraform and provider versions
- [x] 1.5 Configure TFLint
- [ ] 1.6 Add pre-commit hooks

### Week 2: your first module ([guide](guide/phase-1/week-02-first-module.md))
- [ ] 2.1 Module anatomy: create `modules/naming`
- [ ] 2.2 Input variables with validation
- [ ] 2.3 Naming convention with locals
- [ ] 2.4 Tags with `merge()` and the order that wins
- [ ] 2.5 Call the module from `envs/dev`
- [ ] 2.6 Document the module

### Week 3: tests and CI ([guide](guide/phase-1/week-03-testing-and-ci.md))
- [ ] 3.1 First `terraform test` file
- [ ] 3.2 Negative tests with `expect_failures`
- [ ] 3.3 A resource module tested with a mock provider
- [ ] 3.4 ADR-001: Terraform and state strategy
- [ ] 3.5 GitHub Actions CI workflow
- [ ] 3.6 Branch protection and your first PR

**Gate 1, CI green:** a pull request runs fmt, validate, TFLint and `terraform test` in GitHub Actions, goes green, and merges into a protected `main`.

## Phase 2: landing zone modules and policy as code (weeks 4–6, 25 Jan–14 Feb)
Outline: [phase-2-outline.md](guide/phase-2-outline.md)
- [ ] Week 4: network modules (hub, spokes, peering, NSGs, private DNS)
- [ ] Week 5: workload modules (Key Vault, storage + private endpoint, Log Analytics, Container App)
- [ ] Week 6: Checkov + OPA/Conftest rules, ADR-002 and ADR-003

**Gate 2, bad PR blocked:** a PR with public storage or a missing tag fails with a clear message; the fixed PR passes.

## Phase 3: DevSecOps pipeline (weeks 7–9, 15 Feb–7 Mar)
Outline: [phase-3-outline.md](guide/phase-3-outline.md)
- [ ] Week 7: Semgrep, Gitleaks, Trivy with SARIF in the Security tab
- [ ] Week 8: container image, SBOM, Cosign signing, Infracost PR comment
- [ ] Week 9: plan/apply workflow with OIDC and prod approval, Renovate or Dependabot

**Gate 3, pipeline ready:** one PR shows scan results, a cost comment and a signed image; the deploy workflow is ready for credentials.

## Phase 4: Azure sprint and packaging (weeks 10–12, 8–28 Mar)
Outline: [phase-4-outline.md](guide/phase-4-outline.md)
- [ ] Week 10: local dry run, deploy runbook, demo script
- [ ] Week 11: open free account (15 Mar), budget alert, remote state, OIDC, deploy dev then prod
- [ ] Week 12: record the demo, capture the cost, destroy everything, write-up

**Gate 4, repo published:** README with diagram, at least 5 ADRs, demo video, Well-Architected review, Azure resources destroyed.
