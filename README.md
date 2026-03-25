# opella-devops-challenge

Terraform infrastructure for Azure — reusable modules, multi-environment setup, and GitHub Actions pipeline.

> Challenge brief: [docs/CHALLENGE.md](docs/CHALLENGE.md)

---

## Documentation

| File | Purpose |
|---|---|
| [README.md](README.md) | Main entry point — setup, deploy, run tests, pipeline overview |
| [docs/CHALLENGE.md](docs/CHALLENGE.md) | Original brief — requirements and deliverables (read-only archive) |
| [docs/DESIGN.md](docs/DESIGN.md) | Decision record — why things were built the way they were |
| [docs/SCRIPTS.md](docs/SCRIPTS.md) | Script reference — what each script does and how to use it |
| [docs/WORKLOG.md](docs/WORKLOG.md) | Implementation history — what was built and issues encountered |
| [docs/PIPELINE_TEST_PLAN.md](docs/PIPELINE_TEST_PLAN.md) | Manual test procedures — step-by-step pipeline testing guide |
| [infra/modules/vnet/README.md](infra/modules/vnet/README.md) | Module docs — auto-generated inputs, outputs, and usage for the vnet module |

---

## Repository Structure

```
infra/
  modules/
    vnet/             # Reusable Azure VNet module
      test/
        fixture/      # Terratest Terraform fixture (provider + module call)
        vnet_test.go  # Terratest integration tests
      README.md       # Auto-generated module docs (terraform-docs)
  environments/
    dev/              # Dev environment — VNet, VM, Storage
    prod/             # Prod environment — VNet, VM, Storage (prod-grade config)
scripts/
  validate.sh         # Local validation: fmt, lint, validate, plan, Terratest
  setup.sh            # Configure git hooks after cloning
  apply-env.sh        # Local apply + optional destroy (gitignored)
docs/
  DESIGN.md           # Architectural decisions and rationale
  SCRIPTS.md          # Script reference and one-off Azure CLI commands
  PIPELINE_TEST_PLAN.md  # Step-by-step pipeline test plan
  WORKLOG.md          # Running log of progress
  CHALLENGE.md        # Original challenge brief
.github/
  workflows/
    terraform.yml     # CI/CD pipeline — validate, plan, deploy
    destroy.yml       # Manual environment teardown (workflow_dispatch)
.env.example          # Azure credential template (copy to .env)
```

---

## Running Validation

Validation works differently depending on context.

### Locally — `validate.sh`

`validate.sh` is a convenience script for local development. It runs the full check sequence in a single command so you don't have to remember the order. It sources `.env` automatically.

```bash
# Run everything — all modules and both environments
./scripts/validate.sh

# Run a specific environment only (skips modules and Terratest)
./scripts/validate.sh dev
./scripts/validate.sh prod
```

**What it runs:**

| Step | Tool | Module (vnet) | Environments |
|---|---|---|---|
| Format check | `terraform fmt` | ✅ always | ✅ always |
| Init | `terraform init` | ✅ always | ✅ requires ARM_* creds |
| Validate | `terraform validate` | ✅ always | ✅ requires ARM_* creds |
| Lint | `tflint` | ✅ always | ✅ requires ARM_* creds |
| Docs | `terraform-docs` | ✅ always | — |
| Plan | `terraform plan` | ✅ requires ARM_* creds | ✅ requires ARM_* creds |
| Tests | `go test` (Terratest) | ✅ requires ARM_* creds | — |

If `ARM_SUBSCRIPTION_ID` is not set, the steps that require Azure are skipped with a message — format, init, and validate still run.

### In GitHub Actions — explicit workflow steps

The CI pipeline does **not** call `validate.sh`. Each check is a named step in the workflow so pass/fail is visible individually in the GitHub Actions UI.

```
Validate job steps:
  Module | Format check      terraform fmt -check
  Module | Init              terraform init -backend=false
  Module | Validate          terraform validate
  Module | Lint              tflint
  Module | Docs              terraform-docs (gh-actions)
  Dev    | Format check      terraform fmt -check
  Dev    | Init              terraform init
  Dev    | Validate          terraform validate
  Dev    | Lint              tflint
  Prod   | Format check      terraform fmt -check
  Prod   | Init              terraform init
  Prod   | Validate          terraform validate
  Prod   | Lint              tflint

Terratest job (PR only):
  Module | Terratest         go test -timeout 30m
```

Plan is a separate job (PR only) — see the pipeline section below.

---

## Deploying an Environment

### Locally

```bash
# Apply dev (prompts to destroy afterwards to avoid Azure charges)
./scripts/apply-env.sh dev

# Apply prod
./scripts/apply-env.sh prod
```

The script runs: `source .env` → `terraform init` → `terraform apply` → optional `terraform destroy`

**Manual steps (if you prefer):**

Both environments use an `azurerm` backend — a state storage account must exist before running init. Backend config is passed at init time, not hardcoded in `.tf` files, so the same config works locally and in CI.

```bash
source .env

# Copy and fill in the backend config (gitignored — stays local)
cp infra/environments/dev/backend.azurerm.tfbackend.example \
   infra/environments/dev/backend.azurerm.tfbackend
# edit backend.azurerm.tfbackend with your storage account details

terraform -chdir=infra/environments/dev init \
  -backend-config=infra/environments/dev/backend.azurerm.tfbackend
terraform -chdir=infra/environments/dev plan
terraform -chdir=infra/environments/dev apply
```

**No storage account yet?** Provision one first using [github.com/ictari/opella-tfstate](https://github.com/ictari/opella-tfstate), or use the `apply-env.sh` script which checks for it and offers to create it automatically.

**Want to use local state instead?** Override the backend at init time — no `.tf` file changes needed:
```bash
terraform -chdir=infra/environments/dev init \
  -backend-config="path=terraform.tfstate"
```
Note: local state won't be shared with CI — each run will start fresh and may fail if resources already exist in Azure.

### Via GitHub Actions

See the pipeline section below. Deploy jobs run: `terraform init` → `terraform apply -auto-approve`.

---

## Running Tests

```bash
source .env
cd infra/modules/vnet/test
go test -v -timeout 30m
```

The Terratest suite:
1. Creates a temporary resource group with a random suffix (e.g. `terratest-a1b2c3d4-rg`)
2. Runs `terraform apply` against the vnet module fixture — real resources in Azure
3. Asserts VNet ID, subnet IDs, and NSG associations are correct
4. Runs `terraform destroy` on completion — no resources are left behind

---

## GitHub Actions Pipeline

Defined in [`.github/workflows/terraform.yml`](.github/workflows/terraform.yml).

### Release Lifecycle

```
Pull Request opened
  └── validate        fmt, lint, validate across module + dev + prod
  └── terratest       integration test (PR only, runs under dev environment)
  └── plan (dev)      terraform init → plan → upload artifact
  └── plan (prod)     terraform init → plan → upload artifact

Pull Request merged to master
  └── validate        same validation steps
  └── deploy-dev      terraform init → apply (automatic)

Production deploy (manual)
  └── Actions → Run workflow (terraform.yml) → environment: prod
  └── validate        same validation steps
  └── deploy-prod     terraform init → apply (requires manual trigger)

Environment teardown (manual)
  └── Actions → Run workflow (destroy.yml) → environment: dev|prod
  └── terraform destroy (requires typing the environment name to confirm)
```

Terratest runs only on PRs (shift-left). By the time code reaches `master`, it has already passed integration tests. This assumes branch protection rules are in place so that PRs are required and the Terratest check must pass before merge.

### Job Summary

**terraform.yml:**

| Job | Trigger | Needs | Steps |
|---|---|---|---|
| `validate` | push, PR, dispatch | — | fmt, init, validate, lint, docs (×module), fmt, init, validate, lint (×dev+prod) |
| `terratest` | PR only | validate | go test (vnet module integration test) |
| `plan` | PR only | validate | init → plan → upload artifact (×dev, ×prod in parallel) |
| `deploy-dev` | push to master or workflow_dispatch (dev) | validate | init → apply |
| `deploy-prod` | workflow_dispatch (prod) | validate | init → apply |

**destroy.yml:**

| Job | Trigger | Steps |
|---|---|---|
| `destroy` | workflow_dispatch (dev or prod) | confirm env name → init → destroy |

### Key Design Decisions

**Dev deploys automatically on merge** — dev is low-risk. A manual step would add friction with no benefit.

**Prod requires a manual trigger** — nothing reaches prod by accident. `workflow_dispatch` with `environment: prod` must be explicitly initiated. Add a required reviewer on the `prod` GitHub Environment for an additional approval gate.

**Prod does not depend on dev** — chaining prod from dev would block hotfixes and re-deploys where dev hasn't run in the same workflow. Both gate on `validate` only.

**Explicit steps over a script** — the workflow calls each Terraform command directly rather than delegating to `validate.sh`. This makes each step visible as its own pass/fail in the GitHub UI. `validate.sh` remains for local use where a single command is more convenient.

**Authentication** — locally uses `az login` (CLI auth). In CI a Service Principal is used via GitHub Secrets. A production setup would use OIDC (Workload Identity Federation) to eliminate long-lived credentials entirely.

---

## Testing This Project Against Your Azure Account

Two paths: run the pipeline in GitHub, or run Terraform locally.

### Path A — GitHub Actions (no local Terraform needed)

#### 1. Fork the repository

Click **Fork** on GitHub. All steps below apply to your fork.

#### 2. Create an Azure Service Principal

GitHub Actions cannot use a personal `az login` session — it needs a Service Principal.

```bash
az login

az ad sp create-for-rbac \
  --name "sp-opella-github-actions" \
  --role Contributor \
  --scopes /subscriptions/<your-subscription-id> \
  --sdk-auth
```

Note the four values from the JSON output:
```json
{
  "clientId":       "...",   → ARM_CLIENT_ID
  "clientSecret":   "...",   → ARM_CLIENT_SECRET
  "subscriptionId": "...",   → ARM_SUBSCRIPTION_ID
  "tenantId":       "..."    → ARM_TENANT_ID
}
```

#### 3. Generate an SSH key pair (if you don't have one)

```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa
cat ~/.ssh/id_rsa.pub   # copy this — needed below
```

#### 4. Add GitHub Secrets and Variables

**Settings → Secrets and variables → Actions**

**Secrets tab** — sensitive credentials:

| Secret | Value |
|---|---|
| `ARM_SUBSCRIPTION_ID` | Your Azure subscription ID |
| `ARM_TENANT_ID` | Your Azure tenant/directory ID |
| `ARM_CLIENT_ID` | `clientId` from the Service Principal |
| `ARM_CLIENT_SECRET` | `clientSecret` from the Service Principal |
| `VM_SSH_PUBLIC_KEY` | Contents of `~/.ssh/id_rsa.pub` |

**Variables tab** — non-sensitive config, set once at repo level (applies to all environments):

| Variable | Value |
|---|---|
| `TF_BACKEND_RG` | Resource group containing your state storage account |
| `TF_BACKEND_SA` | Storage account name |
| `TF_BACKEND_CONTAINER` | Container name (e.g. `tfstate`) |

> The state storage account must exist before running the pipeline. Provision one using [github.com/ictari/opella-tfstate](https://github.com/ictari/opella-tfstate) or create your own.

#### 5. Create GitHub Environments

**Settings → Environments → New environment** — create `dev` and `prod`.

Optionally add yourself as a required reviewer on `prod` to gate the deploy job with a manual approval.

#### 6. Trigger the pipeline

| What to test | How |
|---|---|
| Validate + Plan | Open a Pull Request against master |
| Deploy Dev | Merge the PR, push to master, or Actions → Run workflow → environment: dev |
| Deploy Prod | Actions → Terraform → Run workflow → environment: prod |

---

### Path B — Local

#### 1. Clone and install

```bash
git clone <repo-url>
cd opella-devops-challenge
brew install terraform tflint terraform-docs go azure-cli
```

#### 2. Login to Azure

```bash
az login
az account show --query '{subscriptionId:id, tenantId:tenantId}' --output table
```

#### 3. Create `.env`

```bash
cp .env.example .env
```

Fill in your values:
```bash
export ARM_SUBSCRIPTION_ID="<your-subscription-id>"
export ARM_TENANT_ID="<your-tenant-id>"
export TF_VAR_vm_ssh_public_key="$(cat ~/.ssh/id_rsa.pub)"
```

> No `ARM_CLIENT_ID` or `ARM_CLIENT_SECRET` needed locally — `az login` handles authentication.

#### 4. Configure git hooks

```bash
./scripts/setup.sh
```

#### 5. Validate

```bash
./scripts/validate.sh
```

#### 6. Deploy

```bash
./scripts/apply-env.sh dev
```

---

## Code Reuse

The following were taken from a personal code collection and adapted for this project:

- **`validate.sh`** — base script for running Terraform checks across modules
- **`.githooks/pre-commit`** — pre-commit hook pattern for enforcing validation before commits

---

## AI Usage

Claude (Anthropic) was used during this challenge to assist with:

- **Code review** — validating module structure, variable types, and locals logic
- **Documentation** — authoring README content, DESIGN.md, and module usage examples
- **Automated docs** — `terraform-docs` configuration and output formatting
- **Git commits** — composing commit messages

All Terraform code was written and understood by the author. AI was used as a reviewer and productivity aid, not as a code generator.

---

## Branching Strategy

For simplicity, all changes are committed directly to `master`. As the sole collaborator on this challenge, a feature branch workflow would add overhead without benefit. In a team setting, branch protection and pull request reviews would be enforced.
