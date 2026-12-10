# Week 1: tools and repo

**Goal:** a GitHub repo where every commit is automatically formatted, validated and linted on your laptop, and a first Terraform run that needs no cloud account.

**Time:** about 6 hours.

---

## 1.1 Install the toolchain

### Why
Terraform turns `.tf` files into API calls. TFLint catches mistakes Terraform itself doesn't, such as invalid VM sizes or unused variables. pre-commit runs both before every commit, so broken code never reaches GitHub. You won't need the Azure CLI until Phase 4.

### Do
Pick your OS:

**Windows:** use WSL2 with Ubuntu. Terraform tooling and pre-commit work far better there.
```powershell
wsl --install -d Ubuntu
```
Then open the Ubuntu terminal and follow the Linux steps. Keep the repo inside the Linux filesystem (`~/code/...`), not under `/mnt/c`, because file access is much faster there.

**macOS:**
```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform pre-commit
```
TFLint is no longer in Homebrew core: it moved to the BUSL licence in v0.51, and its old `install_linux.sh` script has been removed. Install the release binary and check its checksum. Use `darwin_amd64` instead of `darwin_arm64` on an Intel Mac (`uname -m`), and check the [releases page](https://github.com/terraform-linters/tflint/releases) for a newer version.
```bash
cd "$(mktemp -d)"
curl -fLO https://github.com/terraform-linters/tflint/releases/download/v0.66.0/tflint_darwin_arm64.zip
curl -fLO https://github.com/terraform-linters/tflint/releases/download/v0.66.0/checksums.txt
shasum -a 256 -c checksums.txt --ignore-missing   # expect: tflint_darwin_arm64.zip: OK
unzip tflint_darwin_arm64.zip && sudo install -m 755 tflint /usr/local/bin/tflint
```

**Linux / WSL (Ubuntu):**
```bash
# Terraform from HashiCorp's apt repo
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common curl unzip
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt-get update && sudo apt-get install -y terraform

# TFLint (release binary; the old install_linux.sh script was removed)
cd "$(mktemp -d)"
curl -fLO https://github.com/terraform-linters/tflint/releases/download/v0.66.0/tflint_linux_amd64.zip
curl -fLO https://github.com/terraform-linters/tflint/releases/download/v0.66.0/checksums.txt
sha256sum -c checksums.txt --ignore-missing
unzip tflint_linux_amd64.zip && sudo install -m 755 tflint /usr/local/bin/tflint && cd -

# pre-commit
sudo apt-get install -y pipx && pipx ensurepath && pipx install pre-commit
```

Editor: install the **HashiCorp Terraform** extension in VS Code. It gives you formatting on save, autocomplete and inline docs.

### Check
```bash
terraform version    # 1.9 or newer
tflint --version
pre-commit --version
```

### Self-check
- What's the difference between what `terraform validate` catches and what TFLint catches?

### Common mistakes
- On WSL, running the Windows `terraform.exe` by accident. `which terraform` should print a Linux path.
- An old Terraform from a previous install earlier on your `PATH`.

### Learn more
- [Install Terraform](https://developer.hashicorp.com/terraform/install)
- [TFLint](https://github.com/terraform-linters/tflint)

---

## 1.2 Create the GitHub repo and push this scaffold

### Why
A public repo is the portfolio. Committing from day one also shows steady progress in your contribution history, and reviewers notice that.

### Do
1. On GitHub, create a **public**, empty repo named `azure-landing-zone-devsecops` with no README, because you already have one.
2. From this folder:
```bash
git init -b main
git add .
git commit -m "chore: initial scaffold and learning guide"
git remote add origin git@github.com:<your-username>/azure-landing-zone-devsecops.git
git push -u origin main
```
3. Create the folders you'll fill later:
```bash
mkdir -p modules envs/dev envs/prod policy
```
Git doesn't track empty folders. They'll be committed once they have files.

### Check
The repo page on GitHub shows `README.md`, `CLAUDE.md` and `docs/`.

### Self-check
- Why is `.terraform.lock.hcl` committed but `.terraform/` ignored? (Hint: read `.gitignore`.)

### Common mistakes
- Making the repo private and later finding that environment approvals and code scanning need a paid plan for private repos. Keep it public.

---

## 1.3 First Terraform run: init, validate, plan with no cloud

### Why
Before touching Azure, learn the core loop: **write → init → validate → plan → apply**. A config made only of variables, locals and outputs needs no provider, so you can practise the whole loop for free.

### Do
Create `envs/dev/main.tf`:
```hcl
variable "environment" {
  type        = string
  description = "Short environment name."
  default     = "dev"
}

locals {
  prefix = "lz-${var.environment}"
}

output "prefix" {
  value = local.prefix
}
```
Run:
```bash
cd envs/dev
terraform init
terraform validate
terraform plan
terraform apply          # type yes. It only records outputs; no cloud is involved
terraform output prefix
terraform apply -var="environment=prod"   # see how the output changes
terraform destroy        # type yes
cd ../..
```

### Check
`terraform output prefix` printed `"lz-dev"`, and `git status` does **not** show `terraform.tfstate`, because `.gitignore` excludes it.

### Self-check
- What are the jobs of `init`, `plan` and `apply`?
- What is the state file, and why should it never be committed to a public repo?

### Common mistakes
- Running commands from the repo root instead of `envs/dev`. Terraform works on the `.tf` files in the current folder only.

### Learn more
- [Terraform core workflow](https://developer.hashicorp.com/terraform/intro/core-workflow)
- [State](https://developer.hashicorp.com/terraform/language/state)

---

## 1.4 Pin Terraform and provider versions

### Why
Unpinned versions mean the same code can behave differently next month. Pinning is a reliability practice, and the lock file records the exact provider versions used.

### Do
Create `envs/dev/versions.tf`:
```hcl
terraform {
  required_version = ">= 1.9, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}
```
Then:
```bash
cd envs/dev
terraform init -backend=false
terraform validate
cd ../..
```
Copy `main.tf` and `versions.tf` to `envs/prod`, change the `environment` default to `"prod"`, and run the same commands there.

> Check the [azurerm releases](https://registry.terraform.io/providers/hashicorp/azurerm/latest) before pinning. If a newer major version is current, pin that one and tell Claude, so later lessons use it.

### Check
`envs/dev/.terraform.lock.hcl` exists and lists `hashicorp/azurerm`.

### Self-check
- What does `~> 5.0` allow? Would it allow `5.16.0`? `6.0.0`?

### Common mistakes
- Pinning an exact patch version (`= 5.16.0`) everywhere, which makes upgrades painful. Use pessimistic constraints in modules and let the lock file pin exact versions.

### Learn more
- [Version constraints](https://developer.hashicorp.com/terraform/language/expressions/version-constraints)
- [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock)

---

## 1.5 Configure TFLint

### Why
TFLint's Azure ruleset knows things like valid VM sizes and naming rules, which `validate` doesn't check. Catching these before CI keeps your feedback loop fast.

### Do
Create `.tflint.hcl` at the repo root:
```hcl
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "azurerm" {
  enabled = true
  version = "0.33.0" # check https://github.com/terraform-linters/tflint-ruleset-azurerm/releases for the latest
  source  = "github.com/terraform-linters/tflint-ruleset-azurerm"
}
```
Run from the repo root:
```bash
tflint --init
tflint --recursive --config "$(pwd)/.tflint.hcl"
```

### Check
TFLint runs with no errors. To see it work, add `variable "unused" {}` to `envs/dev/main.tf`, rerun it, read the warning, then remove the variable.

### Self-check
- Why does `--recursive` need an absolute path for `--config`? (Hint: it runs once inside each folder.)

### Common mistakes
- Hitting GitHub rate limits on `tflint --init`. Set `GITHUB_TOKEN` in your shell if that happens.

### Learn more
- [TFLint configuration](https://github.com/terraform-linters/tflint/blob/master/docs/user-guide/config.md)
- [Azure ruleset](https://github.com/terraform-linters/tflint-ruleset-azurerm)

---

## 1.6 Add pre-commit hooks

### Why
Hooks run the checks automatically on every `git commit`, so you never push unformatted or invalid code. CI will run the same checks in week 3, so local and CI stay consistent.

### Do
Create `.pre-commit-config.yaml` at the repo root:
```yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v5.0.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-merge-conflict
      - id: detect-private-key

  - repo: https://github.com/antonbabenko/pre-commit-terraform
    rev: v1.96.1
    hooks:
      - id: terraform_fmt
      - id: terraform_validate
      - id: terraform_tflint
        args:
          - --args=--config=__GIT_WORKING_DIR__/.tflint.hcl
```
Then:
```bash
pre-commit autoupdate      # bumps every rev to its latest release
pre-commit install         # installs the git hook
pre-commit run --all-files # first run downloads hook environments
```
Commit:
```bash
git add .
git commit -m "chore: add version pins, tflint and pre-commit hooks"
git push
```

### Check
Break formatting on purpose (put `locals{prefix="x"}` on one line), then run `git commit`. The hook reformats the file and stops the commit. Stage the fixed file and commit again.

### Self-check
- If a teammate skips the hooks with `git commit --no-verify`, what still protects `main`? (Answer: CI plus branch protection, in week 3.)

### Common mistakes
- Forgetting `pre-commit install`. The config file alone does nothing.

### Learn more
- [pre-commit](https://pre-commit.com/)
- [pre-commit-terraform hooks](https://github.com/antonbabenko/pre-commit-terraform)

---

**End of week 1.** Tick 1.1 to 1.6 in `docs/progress.md`. Next: [week 2, your first module](week-02-first-module.md).
