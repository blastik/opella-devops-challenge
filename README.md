# opella-devops-challenge

Terraform infrastructure for Azure — reusable modules, multi-environment setup, and GitHub Actions pipeline.

> Challenge brief: [CHALLENGE.md](CHALLENGE.md)

---

## Repository Structure

```
modules/
  vnet/           # Reusable Azure VNet module
validate.sh       # Format, lint, docs, and validate all modules
setup.sh          # Configure git hooks after cloning
WORKLOG.md        # Running log of decisions and progress
```

---

## Getting Started

### Prerequisites

```bash
brew install terraform tflint terraform-docs
```

### Setup

Run once after cloning to configure git hooks:

```bash
./setup.sh
```

This wires up a pre-commit hook that runs `validate.sh` before every commit.

### Running Checks Manually

```bash
./validate.sh
```

Runs across all modules: `terraform fmt`, `terraform-docs`, `terraform init`, `terraform validate`, `tflint`.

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
