# opella-devops-challenge

Terraform infrastructure for Azure — reusable modules, multi-environment setup, and GitHub Actions pipeline.

> Challenge brief: [CHALLENGE.md](CHALLENGE.md)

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
    dev/              # Dev environment (VNet, VM, Storage, monitoring)
    prod/             # Prod environment
scripts/
  validate.sh         # Format, lint, docs, validate, plan, and test all modules
  setup.sh            # Configure git hooks after cloning
docs/
  DESIGN.md           # Architectural decisions and rationale
  WORKLOG.md          # Running log of progress
  CHALLENGE.md        # Original challenge brief
README.md             # This file
.env.example          # Azure credential template
```

---

## Getting Started

### Prerequisites

```bash
brew install terraform tflint terraform-docs go
```

### Setup

Run once after cloning to configure git hooks:

```bash
./setup.sh
```

This wires up a pre-commit hook that checks for staged credential files and runs `validate.sh` before every commit.

### Azure Credentials

Authentication uses your Azure CLI session — no service principal required.

```bash
# Install Azure CLI and login
brew install azure-cli
az login

# Find your subscription and tenant IDs
az account show

# Copy the example and fill in your values
cp .env.example .env
source .env
```

`.env` is gitignored. The pre-commit hook will block any attempt to stage it.

### Running Checks Manually

```bash
# Run all modules and environments
./scripts/validate.sh

# Run a specific environment only
./scripts/validate.sh dev
./scripts/validate.sh prod
```

| Step | Tool | Modules | Environments |
|------|------|---------|--------------|
| Format | `terraform fmt` | ✅ always | ✅ always |
| Init | `terraform init` | ✅ always | ✅ with ARM_* credentials |
| Validate | `terraform validate` | ✅ always | ✅ with ARM_* credentials |
| Lint | `tflint` | ✅ always | ✅ with ARM_* credentials |
| Docs | `terraform-docs` | ✅ always | — |
| Plan | `terraform plan` | ✅ with ARM_* credentials | ✅ with ARM_* credentials |
| Tests | `go test` (Terratest) | ✅ with ARM_* credentials | — |

### Deploying an Environment

From the environment directory:

```bash
cd infra/environments/dev
source ../../../.env

terraform init
terraform plan -var="vm_ssh_public_key=$(cat ~/.ssh/id_rsa.pub)"
terraform apply -var="vm_ssh_public_key=$(cat ~/.ssh/id_rsa.pub)"
```

**Remote state (Azure Blob — for CI or team use):**
```bash
cp backend.azurerm.tfbackend.example backend.azurerm.tfbackend
# fill in your storage account details
terraform init -backend-config=backend.azurerm.tfbackend -migrate-state
```

> The remote state storage account must exist before `terraform init`. See `DESIGN.md` for details.

### Running Tests Only

```bash
source .env
cd infra/modules/vnet/test
go test -v -timeout 30m
```

The Terratest suite (`vnet_test.go`) does the following:
1. Creates a temporary Azure Resource Group with a random hex suffix (e.g. `terratest-a1b2c3d4-rg`) to avoid naming conflicts
2. Runs `terraform apply` against the vnet module fixture — deploying real resources into Azure
3. Asserts outputs are correct (VNet ID, subnet IDs, NSG associations)
4. Runs `terraform destroy` to clean up all resources on completion, whether the test passes or fails

No resources are left behind after a test run.

Tests run a real `terraform apply` against Azure and destroy all resources on completion.

---

## Code Reuse

The following were taken from my personal code collection and adapted for this project:

- **`validate.sh`** — base script for running Terraform checks across modules
- **`.githooks/pre-commit`** — pre-commit hook pattern for enforcing validation before commits

---

## AI Usage

Claude (Anthropic) was used during this challenge to assist with:

- **Code review** — validating module structure, variable types, and locals logic
- **Documentation** — authoring README content and module usage examples (automated docs via `terraform-docs`)
- **Git commits** — composing commit messages

All Terraform code was written and understood by the author. AI has been used as a reviewer and productivity aid.

---

## Branching Strategy

For simplicity, all changes are committed directly to `master`. As the sole collaborator on this challenge, a feature branch workflow would add overhead without benefit. In a team setting, branch protection and pull request reviews would be enforced.
