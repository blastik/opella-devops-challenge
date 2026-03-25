# Design Decisions

This document captures key architectural and tooling decisions made during this challenge, with rationale.

---

## 1. Variable Strategy: tfvars over Defaults

**Decision:** Environment-specific variables have no defaults in `variables.tf`. Values are explicitly set in `terraform.tfvars` per environment.

**Why no defaults?**
Defaults silently succeed with wrong values — a missing override in `prod` could deploy with `dev` CIDRs or the wrong region. Forcing explicit values means Terraform fails fast if something is missing, which is safer.

**Why tfvars are committed:**
The environment `terraform.tfvars` files contain no secrets — only config values (CIDR ranges, VM sizes, region). They are committed so that both local runs and GitHub Actions CI can use the same values without duplication. The gitignore includes a comment explaining this decision. Sensitive values (ARM credentials, SSH public key) are never in tfvars; they come from `.env` locally and GitHub Secrets in CI.

**In a fully automated enterprise pipeline:** tfvars could be gitignored and all values injected as `TF_VAR_*` environment variables from a secrets manager. This is a valid alternative for orgs that manage all config centrally and never run Terraform locally.

---

## 2. Environment Structure: Folders over Workspaces

**Decision:** Each environment (`dev`, `prod`) has its own folder under `environments/` with its own state.

**Why not Terraform Workspaces?**
Workspaces share a single configuration and only separate state. This means:
- All environments share the same variables — you can't easily give `prod` a larger VM size or different CIDR without workarounds
- It's easy to accidentally target the wrong workspace
- Workspaces are better suited to ephemeral environments (e.g. PR previews), not long-lived infra

**Why not Terragrunt?**
Terragrunt is the industry gold standard for DRY multi-environment Terraform. For a challenge with two environments and one module, the overhead of introducing a new tool outweighs the benefit.

**Chosen approach:** Separate folders give each environment its own state, its own tfvars, and a clear blast radius. Scaling to a third environment is just a new folder.

---

## 2. Resource Group Created by Terraform

**Decision:** The resource group is provisioned as part of the environment, not pre-created manually.

**Why?**
- A single `terraform apply` reproduces the entire environment from zero — nothing is assumed to exist
- `terraform destroy` cleans up completely with no orphaned resources
- Tags on the RG are enforced in code, not applied manually and forgotten

**Exception:** The state backend resource group (`rg-opella-tfstate`) must exist before `terraform init` can run. This is a known chicken-and-egg problem and is handled by a separate bootstrap script.

---

## 3. State Backend: Remote (Azure Blob) for Environments, Local for Tests

**Decision:** Remote state via Azure Blob Storage for all environments. The backend type is `azurerm` in `backend.tf` but contains no values — all config is injected at `terraform init` time via `-backend-config` flags. This means the same `.tf` files work for both local runs and CI without modification. The Terratest fixture always uses local state.

A user who has no storage account can override to local state at init time without touching any `.tf` file:
```bash
terraform -chdir=infra/environments/dev init -backend-config="path=terraform.tfstate"
```
This is not recommended for shared or CI use — local state is not visible to other runs and causes "resource already exists" errors in pipelines.

**Why remote for environments?**
- State locking prevents concurrent applies corrupting state
- Remote state is accessible to CI/CD pipelines
- Sensitive outputs (e.g. connection strings) are not stored locally

**Why local for tests?**
Terratest provisions and destroys ephemeral resources in a single run. Remote state would add cost and complexity for no benefit in that context. A comment in the fixture makes this explicit.

**Iteration note — remote state adopted during pipeline testing:**
The initial implementation used local state for environments. During GitHub Actions testing the following day, multiple pipeline failures occurred because each CI run started with a blank state file — Terraform had no memory of previously deployed resources and attempted to recreate them, resulting in "resource already exists" errors. This confirmed that remote state is not optional for CI/CD — it is a hard requirement. The backend was switched to Azure Blob Storage (`backend "azurerm" {}`), with a separate bootstrap repo ([opella-tfstate](https://github.com/ictari/opella-tfstate)) provisioning the storage account. Backend config is injected at `terraform init` time via `-backend-config` flags in the workflow, keeping the `.tf` files environment-agnostic.

---

## 4. Resource Naming Convention

**General pattern:** `{type}-{project}-{environment}-{location}`

**Resource Group exception:** `{project}-{environment}-{location}-rg`

The resource group uses a `-rg` postfix rather than `rg-` prefix. This is a deliberate preference — postfixing the resource type makes the environment and project immediately visible when resources are sorted alphabetically in the Azure portal, which is the more common view. The type prefix convention (e.g. `rg-`, `vnet-`) follows Azure CAF but is applied to child resources where the type context is less obvious.

**Examples:** `vnet-opella-dev-eastus`, `opella-dev-eastus-rg`

**Storage account exception:** Azure enforces lowercase alphanumeric only with a 24 character maximum, making the standard naming pattern impossible. The storage account uses `st{project}{environment}{random}` (e.g. `stopelladevu5v1r4`) with a random suffix to guarantee global uniqueness. This is a known Azure constraint, not an inconsistency in the convention.

**Known minor inconsistency:** NIC and public IP resources include an extra `-vm-` segment (`nic-vm-`, `pip-vm-`) to distinguish them from other potential NICs/IPs in the same environment. The VM itself does not repeat this (`vm-opella-dev-eastus`). This would be standardised in a production naming module.

**Why?**
- Environment and region are immediately visible in the Azure portal
- Consistent prefix by resource type matches Azure CAF (Cloud Adoption Framework) naming conventions
- Makes cost filtering and alerting by tag/name trivial

---

## 5. Tagging Strategy

**Decision:** A `common_tags` local merges mandatory tags (Environment, ManagedBy, Project) with any caller-supplied tags.

**Why?**
- Enforces a minimum tag set on every resource without requiring callers to repeat them
- Caller can extend but not accidentally omit the mandatory tags
- Enables cost tracking, compliance filtering, and alerting by tag in Azure

---

## 6. Security Choices

- **SSH only** — VM exposes port 22 scoped to `VirtualNetwork`, not the internet
- **No password auth** — VM requires SSH key (`sensitive = true` in variables)
- **Storage locked down** — default network action is `Deny`; only the app subnet is whitelisted
- **Data subnet isolated** — inbound internet traffic explicitly denied via NSG
- **TLS 1.2 enforced** — on the storage account

---

## 7. Observability

Observability resources were designed but commented out in the final deployment to avoid cost on a personal PAYG account. They are not required by the brief.

The following would be added in a production context:
- **Log Analytics Workspace** — central sink for VNet diagnostic metrics
- **`azurerm_monitor_diagnostic_setting`** — forwards VNet AllMetrics to LAW
- **Action Group + Metric Alert** — CPU > 80% for 5 minutes triggers email notification

Placeholders with comments remain in `main.tf`, `outputs.tf`, and `variables.tf` to make the intent clear.

---

## 8. Testing Strategy: Shift-Left, PR-Only Integration Tests

**Decision:** Terratest targets the `vnet` module in isolation via a dedicated fixture and runs only on pull requests — not on merge or manual deploy triggers.

**Why PR-only (shift-left)?**
- Integration tests are a quality gate: they belong at the point where code is reviewed, not at the point where it is deployed
- Running Terratest in parallel with a deploy is wasteful — it creates its own ephemeral resources while the deploy is modifying the real environment
- By the time code reaches `master`, it has already passed Terratest on the PR — re-running it on merge or manual dispatch adds cost and delay with no additional confidence
- This assumes branch protection rules are in place: PRs are required to merge to `master`, and the Terratest check must pass before merge is allowed. Without branch protection, code could be pushed directly to `master` and bypass the test gate entirely

**Why not test the full environment end-to-end?**
- Full environment tests (VM + storage + monitoring) are slow, expensive, and complex to tear down reliably
- The environment layer is mostly wiring — calling the module and passing variables. The risk is low and well covered by `terraform plan`
- Module tests catch the logic that matters: subnet creation, NSG association, output correctness

**Testing pyramid applied to Terraform:**
| Layer | Tool | What it catches |
|---|---|---|
| Module | Terratest (`go test`) — PR only | Real resource creation, output correctness |
| Environment | `terraform validate` | Syntax, types, variable references |
| Environment | `terraform plan` | Provider schema, API-level errors, naming |
| Full integration | Not implemented | Would be added in a production context |

This gives good confidence without the cost of deploying a full environment on every test run.

---

## 9. GitHub Actions: Single Workflow over Separate Pipelines

**Decision:** One workflow file (`terraform.yml`) handles validate, plan, dev deploy, and prod deploy — rather than separate files per environment. A separate `destroy.yml` workflow handles environment teardown.

The full release lifecycle is documented in [README.md](../README.md#github-actions-pipeline). This section covers the rationale behind the structural decisions.

**Why one workflow file over multiple files?**

GitHub Actions supports splitting jobs across multiple workflow files (e.g. `validate.yml`, `deploy-dev.yml`, `deploy-prod.yml`). This was considered and rejected for this project:

- A single file makes the full release lifecycle readable in one place — a reviewer can see how PR, merge, and manual deploy relate to each other without jumping between files
- Secrets and environment variables are declared once at the top rather than duplicated across files
- The gate between dev and prod is enforced by the `if:` condition and trigger type (push vs workflow_dispatch), not by physical file separation — splitting files would create a false sense of isolation without adding any actual protection
- With two environments and one module, the complexity doesn't justify the overhead

**When multiple workflow files would make sense:**
- Many independent pipelines (e.g. separate app and infra repos combined, or many microservices)
- When different teams own different pipelines and need to edit them independently
- When a single file grows beyond ~150 lines and becomes hard to follow

**Why not composite actions or reusable workflows?**

GitHub Actions offers two reuse mechanisms:
- **Composite actions** (`.github/actions/*/action.yml`) — extract repeated steps into a named action called with `uses:`
- **Reusable workflows** (`workflow_call`) — extract entire jobs into a callable workflow

The repeated boilerplate here is `actions/checkout` + `hashicorp/setup-terraform` — two steps, four times. Extracting this into a composite action would save ~6 lines per job but add a new file and an extra layer of indirection that obscures what each job actually does.

The deploy jobs (`deploy-dev`, `deploy-prod`) are the strongest candidate for a reusable workflow since they are structurally identical. In a project with more environments (e.g. dev, staging, uat, prod) this would be the right call. For two environments it adds abstraction without meaningful benefit.

**In a production multi-environment setup the right approach would be:**
```
.github/
  workflows/
    terraform.yml          # validate + plan on PR
    deploy-environment.yml # reusable workflow (workflow_call)
  actions/
    setup-terraform/
      action.yml           # composite: checkout + setup-terraform
```

This was not implemented here to keep the pipeline readable and self-contained for the exercise.

**Why not auto-deploy prod on merge?**
Nothing should reach prod accidentally. Prod requires a deliberate `workflow_dispatch` trigger, and GitHub's environment protection rules can enforce a required reviewer approval before the job runs.

**Why does `deploy-prod` not depend on `deploy-dev`?**
An initial version had `deploy-prod needs: deploy-dev`. This is incorrect: `deploy-dev` only runs on `push` events. A `workflow_dispatch` to prod would never trigger `deploy-dev` in the same run, so `deploy-prod` would be permanently blocked. The correct model is that prod gates on `validate` passing, plus the manual trigger — not on dev having deployed in the same workflow run. Dev and prod are independently releasable.

**tfvars in CI:**
The environment `terraform.tfvars` files are committed to the repo (they contain no secrets — only config values like CIDR ranges and VM sizes). Secrets (`ARM_*`, `VM_SSH_PUBLIC_KEY`) are injected as GitHub Secrets and exposed as environment variables. In a fully automated enterprise setup the tfvars could remain gitignored and all values passed as `TF_VAR_*` secrets, but committing them keeps this exercise runnable without a pipeline.

**Authentication in CI:**
Locally this project uses Azure CLI auth (`az login`). In GitHub Actions a Service Principal is used with secrets:
- `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID`
- `VM_SSH_PUBLIC_KEY`

In a production setup, OIDC (Workload Identity Federation) would replace the client secret entirely — no long-lived credentials stored in GitHub.
