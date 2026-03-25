# Scripts Reference

Reference for the scripts in `scripts/`. For one-off diagnostic CLI commands used during development see [WORKLOG.md](WORKLOG.md).

---

## `scripts/setup.sh`

Configures Git to use the project's hook directory instead of the default `.git/hooks/`.

```bash
./scripts/setup.sh
```

Run once after cloning. Without this, the pre-commit hook won't fire.

---

## `scripts/validate.sh`

Runs the full validation pipeline locally: format check, init, validate, lint, plan, and Terratest.

```bash
# Validate everything (modules + both environments)
./scripts/validate.sh

# Validate a specific environment only
./scripts/validate.sh dev
./scripts/validate.sh prod
```

Steps performed:
1. `terraform fmt -check` — detects formatting issues
2. `terraform init` — downloads providers/modules
3. `terraform validate` — checks config syntax and types
4. `tflint` — lints for deprecated/incorrect usage (skipped if ARM_* vars missing)
5. `terraform plan` — dry-run against Azure (requires credentials)
6. `go test` — Terratest integration test for the vnet module

Requires a `.env` file with Azure credentials (see `.env.example`). The script sources it automatically.

> In GitHub Actions, `validate.sh` is **not** called. Each check is a named step in the workflow so pass/fail is visible individually in the UI. See [README.md](../README.md) for details.

---

## `scripts/apply-env.sh`

Applies Terraform for a given environment. Checks the tfstate storage account exists first, then offers an immediate destroy after apply to avoid Azure costs. Gitignored — local use only.

```bash
./scripts/apply-env.sh dev
./scripts/apply-env.sh prod
```

---

## `scripts/destroy-all.sh`

Destroys all resources across dev, prod, and the tfstate storage account. Asks for confirmation before proceeding. Gitignored — local use only.

```bash
./scripts/destroy-all.sh
```

---

## `.githooks/pre-commit`

Runs automatically on `git commit`. Checks for staged credential files and runs `validate.sh`.

To install:
```bash
./scripts/setup.sh
```

To bypass in an emergency (use sparingly):
```bash
git commit --no-verify -m "message"
```

> In GitHub Actions, hooks do not run — the workflow handles validation directly via named steps.
