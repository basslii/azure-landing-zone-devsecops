# Week 3: tests and CI

**Goal:** modules covered by `terraform test` (including one that uses the azurerm provider, tested with a mock provider and no Azure login), and a GitHub Actions workflow that must pass before anything merges to `main`.

**Time:** about 7 hours.

**Gate 1 at the end of this week:** a pull request runs fmt, validate, TFLint and `terraform test` in GitHub Actions, goes green, and merges into a protected `main`.

---

## 3.1 First `terraform test` file

### Why
`terraform test` runs your module with given inputs and asserts on the results. Tests are what let you refactor a module six months from now without fear, and most portfolio repos have none, so yours stands out.

### Do
Create `modules/naming/tests/naming.tftest.hcl`:
```hcl
# Defaults shared by every run block below
variables {
  workload    = "lz"
  environment = "dev"
  owner       = "basslii"
  cost_centre = "portfolio"
}

run "builds_caf_names" {
  command = plan

  assert {
    condition     = output.names.resource_group == "rg-lz-dev-sea-001"
    error_message = "Resource group name does not follow the CAF pattern."
  }

  assert {
    condition     = output.names.storage_account == "stlzdevsea001"
    error_message = "Storage account name must be lowercase letters and digits only."
  }
}

run "required_tags_cannot_be_overridden" {
  command = plan

  variables {
    extra_tags = {
      owner   = "someone-else"
      project = "demo"
    }
  }

  assert {
    condition     = output.tags.owner == "basslii"
    error_message = "extra_tags must not override required tags."
  }

  assert {
    condition     = output.tags.project == "demo"
    error_message = "extra_tags should be kept when they don't clash."
  }
}

run "longest_names_fit_azure_limits" {
  command = plan

  variables {
    workload    = "abcdefgh" # 8 characters, the maximum allowed
    environment = "prod"
  }

  assert {
    condition     = length(output.names.key_vault) <= 24
    error_message = "Key Vault names must be 24 characters or fewer."
  }

  assert {
    condition     = length(output.names.storage_account) <= 24
    error_message = "Storage account names must be 24 characters or fewer."
  }
}
```
Run:
```bash
cd modules/naming
terraform init
terraform test
cd ../..
```

### Check
All 3 run blocks pass. Then break something on purpose: change `rg-` to `resgrp-` in `main.tf`, run the tests, read the failure, and change it back.

### Self-check
- What's the difference between `command = plan` and `command = apply` in a test?
- A test that never fails proves nothing. How did you confirm these tests can fail?

### Common mistakes
- Running `terraform test` from the repo root. Run it from the module folder, where `tests/` lives.

### Learn more
- [Terraform tests](https://developer.hashicorp.com/terraform/language/tests)

---

## 3.2 Negative tests with `expect_failures`

### Why
Your validation rules are features too. A negative test proves that bad input is **rejected**, so nobody can quietly delete a guardrail.

### Do
Append to `naming.tftest.hcl`:
```hcl
run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "staging"
  }

  expect_failures = [var.environment]
}

run "rejects_uppercase_workload" {
  command = plan

  variables {
    workload = "LZ"
  }

  expect_failures = [var.workload]
}

run "rejects_too_long_workload" {
  command = plan

  variables {
    workload = "abcdefghi" # 9 characters
  }

  expect_failures = [var.workload]
}
```

### Check
`terraform test` passes 6 of 6. Then delete the `environment` validation block, run again, and watch `rejects_unknown_environment` fail. Restore it.

### Self-check
- Why does a negative test **pass** when Terraform reports an error?

---

## 3.3 A resource module tested with a mock provider

### Why
Real modules create Azure resources, which normally needs a subscription. A **mock provider** fakes the azurerm provider: it returns made-up values for computed attributes such as `id`, so you can test your logic with no account and no cost. This is how you'll test every module in Phase 2.

### Do
```bash
mkdir -p modules/resource-group/tests
```
`modules/resource-group/versions.tf`:
```hcl
terraform {
  required_version = ">= 1.9, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
```
`modules/resource-group/variables.tf`:
```hcl
variable "name" {
  type        = string
  description = "Resource group name (use the naming module)."

  validation {
    condition     = startswith(var.name, "rg-")
    error_message = "Resource group names must start with \"rg-\"."
  }
}

variable "location" {
  type        = string
  description = "Azure region."
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply (use the naming module)."

  validation {
    condition     = contains(keys(var.tags), "owner") && contains(keys(var.tags), "cost_centre")
    error_message = "Tags must include owner and cost_centre."
  }
}
```
`modules/resource-group/main.tf`:
```hcl
resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location
  tags     = var.tags
}
```
`modules/resource-group/outputs.tf`:
```hcl
output "id" {
  description = "Resource group ID."
  value       = azurerm_resource_group.this.id
}

output "name" {
  description = "Resource group name."
  value       = azurerm_resource_group.this.name
}
```
`modules/resource-group/tests/resource_group.tftest.hcl`:
```hcl
# Replaces the real azurerm provider: no credentials, no API calls
mock_provider "azurerm" {}

variables {
  name     = "rg-lz-dev-sea-001"
  location = "southeastasia"
  tags = {
    owner       = "basslii"
    cost_centre = "portfolio"
    managed_by  = "terraform"
  }
}

run "creates_resource_group_with_tags" {
  command = apply # safe: the mock provider creates nothing real

  assert {
    condition     = azurerm_resource_group.this.tags["managed_by"] == "terraform"
    error_message = "Tags were not applied to the resource group."
  }

  assert {
    condition     = output.name == "rg-lz-dev-sea-001"
    error_message = "Unexpected resource group name."
  }
}

run "rejects_name_without_prefix" {
  command = plan

  variables {
    name = "my-group"
  }

  expect_failures = [var.name]
}

run "rejects_missing_cost_centre" {
  command = plan

  variables {
    tags = { owner = "basslii" }
  }

  expect_failures = [var.tags]
}
```
Run:
```bash
cd modules/resource-group
terraform init     # downloads the azurerm provider (it's large, so give it a minute)
terraform test
cd ../..
```
Then wire it into `envs/dev/main.tf`:
```hcl
module "resource_group" {
  source = "../../modules/resource-group"

  name     = module.naming.names.resource_group
  location = module.naming.location
  tags     = module.naming.tags
}
```
And add `envs/dev/providers.tf`:
```hcl
provider "azurerm" {
  features {}
  # subscription_id is supplied in Phase 4 via the ARM_SUBSCRIPTION_ID environment variable
}
```
```bash
cd envs/dev && terraform init -backend=false && terraform validate && cd ../..
```
Don't run `terraform plan` in `envs/dev` anymore. It now needs Azure credentials. That's expected until Phase 4.

### Check
`terraform test` in `modules/resource-group` passes 3 of 3, and `terraform validate` passes in `envs/dev`.

### Self-check
- What value does the mock give `azurerm_resource_group.this.id`? Why doesn't that matter for these tests?
- What *can't* a mock-provider test catch? (Think: Azure API rules, quotas, region availability.)

### Common mistakes
- Putting the `provider "azurerm"` block inside the module. It belongs in `envs/*` only.

### Learn more
- [Mocks in Terraform tests](https://developer.hashicorp.com/terraform/language/tests/mocking)

---

## 3.4 ADR-001: Terraform and state strategy

### Why
Architects are judged on the reasoning behind decisions. An ADR is a one-page record of a decision, the options and the trade-offs. Writing it yourself is also excellent AZ-305 practice.

### Do
Copy `docs/adr/0000-template.md` to `docs/adr/0001-terraform-and-state.md` and write it **in your own words**. Cover:
- **Tool:** Terraform vs Bicep vs Pulumi. Think about portability, job market, your team's skills, and day-zero support for new Azure features.
- **State:** where state will live in Phase 4. The usual answer is an Azure Storage account with blob versioning and soft delete, Entra ID auth instead of access keys, and one state file per environment. Why not local state? Why not Terraform Cloud?
- **Consequences:** what you gave up, and what would make you revisit the decision.

### Check
Ask Claude: "Review ADR-001 like an architecture review board would." Revise once.

### Learn more
- [ADR overview](https://adr.github.io/)
- [azurerm backend](https://developer.hashicorp.com/terraform/language/backend/azurerm)

---

## 3.5 GitHub Actions CI workflow

### Why
Local hooks can be skipped. CI can't. This workflow is the first layer of the pipeline you'll keep extending in Phase 3.

### Do
Create `.github/workflows/terraform-ci.yml`:
```yaml
name: terraform-ci

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  lint:
    name: fmt and tflint
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.9.8" # match `terraform version` on your laptop

      - name: terraform fmt
        run: terraform fmt -check -recursive

      - uses: terraform-linters/setup-tflint@v4
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}

      - name: tflint
        run: |
          tflint --init --config "$(pwd)/.tflint.hcl"
          tflint --recursive --config "$(pwd)/.tflint.hcl"
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}

  module-tests:
    name: test ${{ matrix.module }}
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false
      matrix:
        module: [naming, resource-group]
    defaults:
      run:
        working-directory: modules/${{ matrix.module }}
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.9.8"
      - run: terraform init -backend=false
      - run: terraform validate
      - run: terraform test

  validate-envs:
    name: validate ${{ matrix.env }}
    runs-on: ubuntu-latest
    strategy:
      matrix:
        env: [dev, prod]
    defaults:
      run:
        working-directory: envs/${{ matrix.env }}
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.9.8"
      - run: terraform init -backend=false
      - run: terraform validate
```
Before committing, wire the resource-group module into `envs/prod` too, the same way as dev, so both environments match.

### Check
Push to a branch, and the **Actions** tab shows five green jobs: lint, two module tests and two env validations.

### Self-check
- Why `permissions: contents: read` at the top? (Least privilege: the default token can do more than this workflow needs.)
- Why does a new module mean editing the matrix? How could you avoid that later?

### Common mistakes
- A Terraform version in CI that differs from your laptop's, so `fmt` disagrees. Keep them the same.
- Forgetting `fail-fast: false`, so one failing module hides the others' results.

### Learn more
- [GitHub Actions workflow syntax](https://docs.github.com/actions/using-workflows/workflow-syntax-for-github-actions)
- [setup-terraform](https://github.com/hashicorp/setup-terraform)

---

## 3.6 Branch protection and your first PR

### Why
From now on, `main` only changes through a green PR. This is the same rule you'll describe in interviews, and it's what turns your pipeline into a real control.

### Do
1. Work on a branch:
   ```bash
   git switch -c feat/tests-and-ci
   git add .
   git commit -m "test: add terraform tests, resource-group module and CI"
   git push -u origin feat/tests-and-ci
   ```
2. Open a pull request on GitHub and wait for all checks to go green.
3. **Settings → Rules → Rulesets → New branch ruleset** for `main`:
   - Require a pull request before merging (0 approvals is fine when working solo)
   - Require status checks to pass, and add the five CI jobs. They appear in the list once they've run at least once.
   - Block force pushes
4. Merge the PR.
5. Prove the gate works: open a second PR that breaks formatting or a test. Confirm GitHub won't let you merge it, then close it.

### Check: Gate 1
- [ ] A PR ran fmt, tflint, validate and `terraform test` in Actions and went green
- [ ] `main` is protected and a red PR can't merge

### Self-check
- Walk through what happens, step by step, from `git push` to merge. Say it out loud as if you were in an interview.

---

**End of Phase 1.** Tick 3.1 to 3.6 and Gate 1 in `docs/progress.md`. Next: [Phase 2 outline](../phase-2-outline.md). Ask Claude to write the detailed week 4 lesson first.
