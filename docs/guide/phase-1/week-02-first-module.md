# Week 2: your first module

**Goal:** a `naming` module that produces consistent Azure resource names and a required tag set, used by `envs/dev`. It needs no provider and no cloud.

**Time:** about 6 hours.

**Why this module first:** names and tags touch every resource. Getting them right once, in one place, is the most common first module in real landing zones. Tags also drive cost reporting, which AZ-305 covers under governance.

---

## 2.1 Module anatomy: create `modules/naming`

### Why
A module is just a folder of `.tf` files. The standard file split makes modules readable to anyone who opens them.

### Do
```bash
mkdir -p modules/naming/tests
touch modules/naming/{versions.tf,variables.tf,main.tf,outputs.tf,README.md}
```
`modules/naming/versions.tf`:
```hcl
terraform {
  required_version = ">= 1.9, < 2.0"
}
```
This module only computes strings, so it declares **no providers**. That keeps it fast and testable anywhere.

| File | Holds |
| --- | --- |
| `versions.tf` | Terraform and provider version constraints |
| `variables.tf` | Inputs |
| `main.tf` | Logic: locals and resources |
| `outputs.tf` | What callers can use |
| `README.md` | How to use it |

### Check
`ls modules/naming` shows the five files and `tests/`.

### Self-check
- Why should a reusable module **never** contain a `provider "azurerm" {}` block?

---

## 2.2 Input variables with validation

### Why
Validation rejects bad input at plan time with a clear message, instead of letting Azure reject it halfway through an apply. It's guardrails as code at the smallest scale.

### Do
`modules/naming/variables.tf`:
```hcl
variable "workload" {
  type        = string
  description = "Short workload code, 2-8 lowercase letters or digits (e.g. \"lz\", \"shop\")."

  validation {
    condition     = can(regex("^[a-z0-9]{2,8}$", var.workload))
    error_message = "Workload must be 2-8 lowercase letters or digits."
  }
}

variable "environment" {
  type        = string
  description = "Environment name."

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be \"dev\" or \"prod\"."
  }
}

variable "location" {
  type        = string
  description = "Azure region."
  default     = "southeastasia"

  validation {
    condition     = contains(["southeastasia", "eastasia"], var.location)
    error_message = "Location must be southeastasia or eastasia."
  }
}

variable "instance" {
  type        = string
  description = "Three-digit instance number."
  default     = "001"

  validation {
    condition     = can(regex("^[0-9]{3}$", var.instance))
    error_message = "Instance must be exactly three digits, e.g. \"001\"."
  }
}

variable "owner" {
  type        = string
  description = "Person or team accountable for the resources."

  validation {
    condition     = length(trimspace(var.owner)) > 0
    error_message = "Owner must not be empty."
  }
}

variable "cost_centre" {
  type        = string
  description = "Cost centre for billing reports."
}

variable "extra_tags" {
  type        = map(string)
  description = "Optional additional tags. Cannot override required tags."
  default     = {}
}
```

### Check
```bash
cd modules/naming && terraform init && terraform validate && cd ../..
```

### Self-check
- Why limit `workload` to 8 characters? (You'll see in 2.3: Key Vault and storage names max out at 24.)
- What does `can()` do, and why wrap `regex()` in it?

### Common mistakes
- Writing `error_message` as a fragment. Write a full sentence that starts with a capital letter and ends with a full stop, as older Terraform versions required.

### Learn more
- [Input variables and validation](https://developer.hashicorp.com/terraform/language/values/variables#custom-validation-rules)

---

## 2.3 Naming convention with locals

### Why
Microsoft's Cloud Adoption Framework (CAF) recommends `<type>-<workload>-<env>-<region>-<instance>`, such as `rg-lz-dev-sea-001`. Some resources have stricter rules. Storage accounts allow only lowercase letters and digits, up to 24 characters. Key Vault allows up to 24 characters. Encoding those rules once prevents painful renames later, since most Azure resources can't be renamed.

### Do
`modules/naming/main.tf`:
```hcl
locals {
  region_codes = {
    southeastasia = "sea"
    eastasia      = "ea"
  }
  region = local.region_codes[var.location]

  # e.g. "lz-dev-sea-001"
  suffix = "${var.workload}-${var.environment}-${local.region}-${var.instance}"

  names = {
    resource_group  = "rg-${local.suffix}"
    virtual_network = "vnet-${local.suffix}"
    subnet          = "snet-${local.suffix}"
    nsg             = "nsg-${local.suffix}"
    log_analytics   = "log-${local.suffix}"
    key_vault       = "kv-${local.suffix}"
    # Storage: lowercase letters and digits only, no hyphens
    storage_account = "st${var.workload}${var.environment}${local.region}${var.instance}"
  }
}
```
`modules/naming/outputs.tf`:
```hcl
output "names" {
  description = "Resource names following the CAF convention."
  value       = local.names
}

output "location" {
  description = "Azure region passed in, for convenience."
  value       = var.location
}
```

### Check
Work out the longest possible Key Vault name by hand: workload 8 + `prod` + `sea` + `001`. Is it ≤ 24? You'll prove this with a test in week 3.

### Self-check
- Why use a `locals` map for the names instead of seven separate outputs?
- Why `sea` instead of `southeastasia` in the name?

### Learn more
- [CAF naming convention](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming)
- [CAF resource abbreviations](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-abbreviations)
- [Azure naming rules per resource](https://learn.microsoft.com/azure/azure-resource-manager/management/resource-name-rules)

---

## 2.4 Tags with `merge()` and the order that wins

### Why
Tags power cost reports and Azure Policy. Callers should be able to add tags but **not** overwrite required ones. `merge()` keeps the last value for a duplicate key, so argument order matters.

### Do
Add to the `locals` block in `main.tf`:
```hcl
  required_tags = {
    workload    = var.workload
    environment = var.environment
    owner       = var.owner
    cost_centre = var.cost_centre
    managed_by  = "terraform"
  }

  # extra_tags first, required_tags last, so required tags always win
  tags = merge(var.extra_tags, local.required_tags)
```
Add to `outputs.tf`:
```hcl
output "tags" {
  description = "Required tags merged with extra_tags. Required tags take precedence."
  value       = local.tags
}
```

### Check
```bash
cd modules/naming && terraform validate && cd ../..
```

### Self-check
- If someone passes `extra_tags = { owner = "someone-else" }`, what will `owner` be? Why?
- What would change if you swapped the order in `merge()`?

### Learn more
- [merge function](https://developer.hashicorp.com/terraform/language/functions/merge)
- [Azure tagging strategy](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-tagging)

---

## 2.5 Call the module from `envs/dev`

### Why
Environments are thin compositions. They call modules with environment-specific values and hold no logic of their own. That's what keeps dev and prod consistent.

### Do
Replace `envs/dev/main.tf` with:
```hcl
module "naming" {
  source = "../../modules/naming"

  workload    = "lz"
  environment = "dev"
  owner       = "basslii"
  cost_centre = "portfolio"
  extra_tags = {
    project = "azure-landing-zone-devsecops"
  }
}

output "names" {
  value = module.naming.names
}

output "tags" {
  value = module.naming.tags
}
```
Run:
```bash
cd envs/dev
terraform init -backend=false   # re-init: a new module was added
terraform validate
terraform plan                  # no resources yet; read the planned outputs
cd ../..
```
Do the same in `envs/prod` with `environment = "prod"`.

> `terraform plan` works here because nothing uses the azurerm provider yet. Once real resources arrive in Phase 2, plan needs Azure credentials, so you'll rely on `validate` and `terraform test` until Phase 4.

### Check
The plan output shows `rg-lz-dev-sea-001` and `stlzdevsea001`, and the tags include `managed_by = "terraform"`.

### Self-check
- Try `environment = "staging"` in `envs/dev`. Where does the error appear and what does it say? Change it back.

---

## 2.6 Document the module

### Why
A module without a README gets misused. Reviewers read READMEs first.

### Do
Write `modules/naming/README.md` yourself, with:
- one line on what the module does
- a usage example (copy the `module "naming"` block)
- an inputs table and an outputs table
- the naming pattern and the two special cases (storage, Key Vault)

Optional: install [terraform-docs](https://terraform-docs.io/) and run `terraform-docs markdown table modules/naming` to generate the inputs and outputs tables.

Commit:
```bash
git add .
git commit -m "feat(naming): add naming and tagging module"
git push
```

### Check
Ask Claude: "Review my naming module and README."

---

**End of week 2.** Tick 2.1 to 2.6. Next: [week 3, tests and CI](week-03-testing-and-ci.md).
