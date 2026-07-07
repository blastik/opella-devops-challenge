# Workflow Sequence

This repository uses separate workflows for clarity and safer operations.

## 1) Continuous Integration (automatic)
- File: `ci.yml`
- Trigger: push/pull request on `develop`, `uat`, and `main`.
- Purpose: quality checks (`fmt`, `init -backend=false`, `validate`, `tflint`).

## 2) CD Dev (branch-driven)
- File: `cd-dev.yml`
- Trigger:
  - automatic via push to `develop`
- Uses reusable workflow: `terraform.yml`
- Default behavior:
  - branch-triggered run: applies in `dev`

## 3) CD QA / CD Prod (branch-driven + approval gates)
- Files: `cd-qa.yml`, `cd-prod.yml`
- Trigger:
  - push to `uat` for QA
  - push to `main` for Prod
- Uses reusable workflow: `terraform.yml`
- Default behavior:
  - each environment job uses GitHub Environments for approval gating

Environment setup:
- `dev`: target environment name `dev`
- `qa`: target environment name `qa`
- `prod`: target environment name `prod`
- Configure required reviewers for `qa` and `prod`
- Store Azure OIDC secrets per environment so each deployment can use a distinct identity if needed

## 4) Destroy Flow (manual with approval)
- File: `destroy.yml`
- Trigger: manual only (`workflow_dispatch`)
- Safety controls:
  - two-phase execution: `plan_destroy` -> `apply_destroy`
  - `apply_destroy` runs only when `apply_destroy=true`
  - required typed confirmation: `destroy-<environment>`
  - environment-scoped approval gate using GitHub Environments
  - OIDC and secrets are resolved from the selected environment (`dev`, `qa`, or `prod`)
- Behavior:
  - generates and uploads `tfdestroy` + `tfdestroy.txt`
  - apply always uses the saved destroy plan artifact

## 5) Reusable deployment workflow
- File: `terraform.yml`
- Jobs:
  1. `plan`
  2. `apply` (only when `run_apply=true`)
- Security:
  - OIDC auth (`azure/login` + `ARM_USE_OIDC=true`)
  - least required workflow permissions (`id-token: write`, `contents: read`)
- Reliability:
  - per-environment concurrency controls
  - saved plan artifact (`tfplan`) consumed by apply job
  - plan summary (`tfplan.txt`) uploaded and previewed in step summary


  ENV - DEV
  ![DEV](image.png)

  ENV - UAT
  ![UAT](image-1.png)

  ENV - PROD
  ![PROD](image-2.png)
