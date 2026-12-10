# Phase 2 outline: landing zone modules and policy as code (weeks 4–6)

> **For Claude:** before teaching a week, write `docs/guide/phase-2/week-0N-<topic>.md` in the same format as Phase 1 (Goal, Why, and per step: Do / Check / Self-check / Common mistakes / Learn more). Every module gets `terraform test` with `mock_provider "azurerm"` and is added to the CI matrix. No real Azure yet.

**Gate 2, bad PR blocked:** a PR with public storage or a missing tag fails CI with a clear message; the fixed PR passes.

## Week 4: network modules (25–31 Jan)

Concepts: hub-spoke topology, address planning, VNet peering, NSGs, private DNS zones. AZ-305 area: design network solutions.

1. **Address plan.** Write `docs/network-plan.md`: hub `10.0.0.0/16`, spoke-dev `10.1.0.0/16`, spoke-prod `10.2.0.0/16`, with subnets per purpose. Learn `cidrsubnet()` and practise it in `terraform console`.
2. **`modules/virtual-network`.** VNet plus subnets from a `map(object)` using `for_each`. Test: subnet count and CIDRs.
3. **`modules/nsg`.** NSG with rules from a variable, associated to subnets. Default deny inbound from the internet. Test: no rule allows `*` inbound on 22 or 3389.
4. **`modules/hub`.** Hub VNet, plus Azure Firewall and VPN Gateway behind `enable_firewall` / `enable_vpn_gateway` flags that default to `false`. Explain why: cost. Test: the flags off means zero firewall resources.
5. **Peering.** Hub ↔ spoke peering in both directions. Test: two peerings per spoke.
6. **Private DNS zones.** For `privatelink.blob.core.windows.net` and `privatelink.vaultcore.azure.net`, linked to the hub.
7. **Compose** in `envs/dev` and `envs/prod`. Add a diagram (draw.io or Mermaid) in `docs/`.

## Week 5: workload modules (1–7 Feb, Chinese New Year week, so keep it light)

Concepts: private endpoints, Key Vault RBAC, diagnostic settings, managed identity. AZ-305 areas: identity, governance, data storage, monitoring.

1. **`modules/log-analytics`.** Workspace with retention as a variable.
2. **`modules/key-vault`.** RBAC mode, purge protection on, public network access off, a private endpoint, diagnostics to Log Analytics.
3. **`modules/storage-account`.** `allow_nested_items_to_be_public = false`, TLS 1.2 minimum, shared keys off, a private endpoint, diagnostics.
4. **`modules/container-app`.** A Container Apps environment plus one hello-world app with a system-assigned managed identity. You'll build your own image in week 8.
5. **Tests** for each, including security assertions (for example, public access is false).
6. **Compose** into the spoke resource groups.

## Week 6: policy as code (8–14 Feb)

Concepts: shift-left security, static analysis vs policy engines, the "policy as code" pattern. AZ-305 area: governance (and how Azure Policy relates to these pipeline checks).

1. **Checkov.** Run locally on the repo, read the findings, fix the real ones, and suppress the rest with a written reason (`#checkov:skip=CKV_...:reason`).
2. **Add Checkov to CI** with a pre-commit hook too.
3. **OPA/Conftest custom rules** in `policy/`, written in Rego against `terraform show -json` style input or HCL via Conftest's HCL2 parser:
   - deny storage with public blob access
   - deny resources missing the `owner` or `cost_centre` tag
   - deny NSG rules open to `0.0.0.0/0` on 22 or 3389
4. **Rego unit tests** (`conftest verify`).
5. **Add Conftest to CI.**
6. **ADR-002:** hub-spoke vs single VNet vs Virtual WAN. **ADR-003:** Checkov + Conftest in the pipeline vs Azure Policy only, and why you'd use both in production.
7. **Gate 2 demo:** open a PR with a public storage account and a missing tag. CI fails with readable messages. Fix it, and it passes. Take screenshots for the README.
