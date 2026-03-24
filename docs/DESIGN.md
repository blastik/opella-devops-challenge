# Design Decisions

This document captures key architectural and tooling decisions made during this challenge, with rationale.

---

## 1. Variable Strategy: tfvars over Defaults

**Decision:** Environment-specific variables have no defaults in `variables.tf`. Values are explicitly set in `terraform.tfvars` per environment.

**Why no defaults?**
Defaults silently succeed with wrong values — a missing override in `prod` could deploy with `dev` CIDRs or the wrong region. Forcing explicit values means Terraform fails fast if something is missing, which is safer.

**Why tfvars for this exercise?**
`terraform.tfvars` is included for local testing convenience only and is not gitignored in this repo. In a normal project this file would be gitignored — variables would be supplied by GitHub Actions via `TF_VAR_*` secrets and never committed. It is retained here solely to allow the exercise to be run and tested locally without a pipeline.

**In a pipeline:** `terraform.tfvars` would not be used at all. Variables and credentials are injected as `TF_VAR_*` environment variables from GitHub Secrets or a secrets manager. The tfvars file would be gitignored or absent entirely in that context.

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

**Decision:** Local state by default for this exercise. The backend is configured at `terraform init` time via a `-backend-config` file, making it trivial to switch to Azure Blob Storage without changing any `.tf` files. The Terratest fixture always uses local state.

**Why remote for environments?**
- State locking prevents concurrent applies corrupting state
- Remote state is accessible to CI/CD pipelines
- Sensitive outputs (e.g. connection strings) are not stored locally

**Why local for tests?**
Terratest provisions and destroys ephemeral resources in a single run. Remote state would add cost and complexity for no benefit in that context. A comment in the fixture makes this explicit.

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

## 8. Testing Strategy: Module Isolation over Full Integration

**Decision:** Terratest targets the `vnet` module in isolation via a dedicated fixture. The environment layer is validated by `terraform plan` only.

**Why not test the full environment end-to-end?**
- Full environment tests (VM + storage + monitoring) are slow, expensive, and complex to tear down reliably
- The environment layer is mostly wiring — calling the module and passing variables. The risk is low and well covered by `terraform plan`
- Module tests catch the logic that matters: subnet creation, NSG association, output correctness

**Testing pyramid applied to Terraform:**
| Layer | Tool | What it catches |
|---|---|---|
| Module | Terratest (`go test`) | Real resource creation, output correctness |
| Environment | `terraform validate` | Syntax, types, variable references |
| Environment | `terraform plan` | Provider schema, API-level errors, naming |
| Full integration | Not implemented | Would be added in a production context |

This gives good confidence without the cost of deploying a full environment on every test run.
