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

---

## 8. VM SKU Quota Issues — Diagnosis and Fix

During initial applies in `eastus`, multiple VM sizes failed with quota errors. The following Azure CLI commands were used to diagnose the issue.

**Check VM quota for all families in a region:**
```bash
az vm list-usage --location eastus --output table
```
A limit of `0` means no quota — the SKU will fail on apply even if it appears as available in `list-skus`.

**List available VM SKUs (no location restrictions):**
```bash
az vm list-skus --location eastus --resource-type virtualMachines --output table \
  | grep -v "NotAvailableForSubscription"
```

**Find unrestricted SKUs as JSON (more reliable than table grep):**
```bash
az vm list-skus --location eastus --resource-type virtualMachines \
  | python3 -c "
import json, sys
data = json.load(sys.stdin)
for sku in data:
    restr = [r for r in sku.get('restrictions', []) if r.get('type') == 'Location']
    if not restr:
        print(sku['name'])
" | grep "Standard_D"
```

**What was found:** `Standard_B4pls_v2` and `Standard_B2pls_v2` both failed — `standardBpsv2Family` has 0 quota in eastus on this account. `Standard DSv3 Family vCPUs — Limit: 10` was available. Both dev and prod were changed to `Standard_D2s_v3` (x64) with a matching x64 Ubuntu image (`22_04-lts`).

---

## 9. Remote State Adopted During Pipeline Testing

Initial implementation used local state for environments. During GitHub Actions testing, multiple pipeline failures occurred because each CI run started with a blank state file — Terraform attempted to recreate existing resources, resulting in "resource already exists" errors.

Remote state was adopted: a separate bootstrap repo (`opella-tfstate`) provisions an Azure Blob Storage account. The `backend.tf` files were changed from `local` to `azurerm`, with config injected at init time via `-backend-config` flags.

**Verify resources after apply:**
```bash
# All resources in a resource group
az resource list --resource-group <rg-name> --output table

# VM running state
az vm list --resource-group <rg-name> --show-details --output table

# Storage account details
az storage account show --name <storage-name> --resource-group <rg-name> \
  --query "{name:name, sku:sku.name, replication:sku.tier}" --output table
```
