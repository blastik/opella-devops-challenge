# Work Log

## 1. Created `vnet` Module

Built initial Terraform module under `modules/vnet/` for deploying an Azure Virtual Network.

**Files created:**
- `main.tf` — VNet, subnets, NSGs, NSG rules, subnet-NSG associations, optional DDoS protection
- `variables.tf` — input variables with types and descriptions
- `locals.tf` — flattened NSG rules map for `for_each` iteration
- `output.tf` — VNet ID/name/address space, subnet IDs/prefixes, NSG IDs
- `versions.tf` — Terraform `>= 1.5.0`, azurerm `~> 3.0`

---

## 2. Installed Tooling

```bash
brew install tflint
brew install terraform-docs
```

---

## 3. Set Up terraform-docs

Created `.terraform-docs.yml` in the module directory to configure doc generation.

Created `modules/vnet/README.md` with a usage example and `<!-- BEGIN_TF_DOCS --> / <!-- END_TF_DOCS -->` markers for auto-injection.

To regenerate docs:
```bash
cd modules/vnet && terraform-docs .
```

---

## 4. Static Validation (Option A) — Passed

```bash
cd modules/vnet
terraform init
terraform validate
tflint --init && tflint
```

All checks passed.

---

## 5. Created `validate.sh`

Shell script in the project root that runs all checks across every module under `modules/`:

1. `terraform fmt` — auto-format
2. `terraform-docs` — regenerate README
3. `terraform init` — download providers
4. `terraform validate` — validate HCL
5. `tflint` — lint

```bash
./validate.sh
```

---

## 6. Added `.gitignore`

Excluded Terraform ephemeral and sensitive files from version control:

- `.terraform/` — provider binaries
- `*.tfstate`, `*.tfstate.backup` — state files
- `*.tfplan` — plan outputs (can contain sensitive data)
- `*.tfvars` — variable files (may contain secrets)

`.terraform.lock.hcl` is **committed** to pin provider versions.

---

## 7. Pre-commit Hook & `setup.sh`

Added a pre-commit hook that runs `validate.sh` before every commit, blocking commits if any check fails.

Hooks are stored in `.githooks/` (tracked in git) rather than `.git/hooks/` (untracked).

After cloning, run once:

```bash
./setup.sh
```

This runs `git config core.hooksPath .githooks` to wire up the hooks.
