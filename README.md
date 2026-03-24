# opella-devops-challenge

Terraform infrastructure for Azure — reusable modules, multi-environment setup, and GitHub Actions pipeline.

> Challenge brief: [CHALLENGE.md](CHALLENGE.md)

---

## Repository Structure

```
modules/
  vnet/               # Reusable Azure VNet module
    test/
      fixture/        # Terratest Terraform fixture (provider + module call)
      vnet_test.go    # Terratest integration tests
    README.md         # Auto-generated module docs (terraform-docs)
validate.sh           # Format, lint, docs, validate, and test all modules
setup.sh              # Configure git hooks after cloning
.env.example          # Azure credential template
WORKLOG.md            # Running log of decisions and progress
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
./validate.sh
```

Runs across all modules:

| Step | Tool | Description |
|------|------|-------------|
| Format | `terraform fmt` | Auto-fix HCL formatting |
| Docs | `terraform-docs` | Regenerate module README |
| Init | `terraform init` | Download providers |
| Validate | `terraform validate` | Check syntax, types, references |
| Lint | `tflint` | Azure-specific lint rules |
| Tests | `go test` | Terratest integration tests (skipped if ARM_* not set) |

### Running Tests Only

```bash
source .env
cd modules/vnet/test
go test -v -timeout 30m
```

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
