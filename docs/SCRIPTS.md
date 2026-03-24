# Scripts Reference

A record of scripts used during development — both the project scripts in `scripts/` and one-off Azure CLI commands run to diagnose and fix issues.

---

## Project Scripts

### `scripts/setup.sh`

Configures Git to use the project's hook directory instead of the default `.git/hooks/`.

```bash
./scripts/setup.sh
```

Run once after cloning. Without this, the pre-commit hook won't fire.

---

### `scripts/validate.sh`

Runs the full validation pipeline: format check, init, validate, lint, plan, and integration tests.

```bash
# Validate everything (modules + both environments)
./scripts/validate.sh

# Validate a specific environment only
./scripts/validate.sh dev
./scripts/validate.sh prod

# Validate the vnet module tests only
./scripts/validate.sh module
```

Steps performed:
1. `terraform fmt -check` — detects formatting issues
2. `terraform init` — downloads providers/modules
3. `terraform validate` — checks config syntax and types
4. `tflint` — lints for deprecated/incorrect usage (skipped if ARM_* vars missing)
5. `terraform plan` — dry-run against Azure (requires credentials)
6. `go test` — Terratest integration test for the vnet module

Requires a `.env` file with Azure credentials (see `.env.example`). The script sources it automatically.

---

### `scripts/apply-env.sh`

Applies Terraform for a given environment, then offers an immediate destroy to avoid Azure costs.

```bash
./scripts/apply-env.sh dev
./scripts/apply-env.sh prod
```

After a successful apply it prompts:

```
Destroy resources now? [y/N]
```

This file is gitignored (personal/local use only — not for CI/CD).

---

## One-off Azure CLI Commands

Commands run during development to diagnose quota and SKU availability issues.

### List available VM SKUs in a region (no location restrictions)

```bash
# Table output — pipe through grep to filter
az vm list-skus --location eastus --resource-type virtualMachines --output table \
  | grep -v "NotAvailableForSubscription"
```

### Check VM quota for all families in a region

```bash
az vm list-usage --location eastus --output table
```

Useful columns: **CurrentValue** (used) and **Limit** (quota). A limit of `0` means no quota — the SKU will fail on apply even if it appears in `list-skus`.

### Find families with available quota

```bash
# Show families with non-zero quota
az vm list-usage --location eastus --output table \
  | awk '$3 > 0 || $4 > 0'
```

### Find unrestricted SKUs as JSON (more reliable than table grep)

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

### Why these commands were needed

During `prod` apply, `Standard_B4pls_v2` and `Standard_B2pls_v2` both failed with:

```
OperationNotAllowed: Operation could not be completed as it results in exceeding
approved standardBpsv2Family Cores quota of 0.
```

The SKU appeared as available in `list-skus` (no location restrictions), but the family quota was 0. Running `list-usage` revealed `Standard Bpsv2 Family vCPUs — Limit: 0` confirming it.

`Standard DSv3 Family vCPUs — Limit: 10` was available, so prod was changed to `Standard_D2s_v3` (x64) with a matching x64 Ubuntu image (`22_04-lts`).

### Verify resources after apply

```bash
# Check all resources in a resource group
az resource list --resource-group <rg-name> --output table

# Check VM running state
az vm list --resource-group <rg-name> --show-details --output table \
  | grep -E "name|powerState"

# Check storage account
az storage account show --name <storage-name> --resource-group <rg-name> \
  --query "{name:name, sku:sku.name, replication:sku.tier}" --output table
```

---

## Git Hooks

### `.githooks/pre-commit`

Runs automatically on `git commit`. Checks for staged credential files and runs `validate.sh`.

To install:
```bash
./scripts/setup.sh
```

To bypass in an emergency (use sparingly):
```bash
git commit --no-verify -m "message"
```

> Note: In CI/CD (GitHub Actions), hooks do not run — the workflow handles validation directly via `validate.sh`.
