# Pipeline Test Plan

Manual test plan for verifying the jobs in `.github/workflows/terraform.yml` and `.github/workflows/destroy.yml`.

**Prerequisites:**
- Repo is public on GitHub
- GitHub Secrets are configured: `ARM_SUBSCRIPTION_ID`, `ARM_TENANT_ID`, `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `VM_SSH_PUBLIC_KEY`
- GitHub Environments `dev` and `prod` exist (Settings → Environments)

---

## Step 1 — Validate (PR trigger)

**Goal:** Confirm the validate job runs on a pull request and catches formatting/lint errors.

### 1a — Validate passes on a clean PR

1. Create a feature branch: `git checkout -b test/pipeline-validate`
2. Make a trivial change (e.g. add a comment to `infra/environments/dev/main.tf`)
3. Push the branch: `git push -u origin test/pipeline-validate`
4. Open a Pull Request against `master` on GitHub
5. Navigate to the PR → **Checks** tab

**Expected:**
- `Validate` job appears and turns green
- All steps pass: fmt, tflint, terraform validate, terraform-docs
- `Terratest` job appears and turns green (runs under dev environment for Azure credentials)
- `Plan` jobs appear for dev and prod

### 1b — Validate fails on a formatting error

1. On the same branch, introduce a deliberate fmt error (e.g. misalign an `=` in a `.tf` file without running `terraform fmt`)
2. Push the change
3. Observe the PR Checks tab

**Expected:**
- `Validate` job fails on the **Format** step
- Subsequent steps do not run (fail-fast)
- The `plan` job does not start (it `needs: validate`)

4. Fix the formatting error, push again
5. Confirm the validate job goes green before continuing

---

## Step 2 — Plan (PR trigger)

**Goal:** Confirm both dev and prod plans run in parallel on a PR and artifacts are uploaded.

> Continue using the same open PR from Step 1 (validate should be green).

1. Navigate to the PR → **Checks** tab
2. Confirm two `Plan` jobs appear: `Plan (dev)` and `Plan (prod)`

**Expected:**
- Both plan jobs run after validate completes
- Each job shows `Terraform Init` and `Terraform Plan` steps passing
- No resources are created — plan output only

3. Navigate to the workflow run → **Summary** tab → **Artifacts** section

**Expected:**
- Two artifacts are present: `dev-plan` and `prod-plan`
- Download `dev-plan` and confirm it contains a `.tfplan` binary file

4. **Do not merge the PR yet** — close it or leave it open. The deploy-dev test uses a direct push.

---

## Step 3 — Deploy Dev (push to master)

**Goal:** Confirm dev deploys automatically on merge/push to master.

> Note: Since this project commits directly to master (no branch protection), this can be tested with a direct push. In a team setting this would be the PR merge.

1. Make a safe, observable change to the dev environment — e.g. add a tag to `infra/environments/dev/terraform.tfvars`:
   ```
   tags = {
     CostCenter  = "Engineering"
     TestDeploy  = "pipeline-test"
   }
   ```
2. Commit and push directly to master: `git push origin master`
3. Navigate to GitHub → **Actions** tab

**Expected:**
- A new workflow run appears triggered by `push`
- `Validate` job runs and passes
- `Deploy Dev` job starts automatically after validate (no manual action required)
- `Plan` job does **not** run (it is PR-only)
- `Terratest` job does **not** run (it is PR-only — tests are shifted left)
- `Deploy Prod` job does **not** run (it is workflow_dispatch only)

4. Wait for `Deploy Dev` to complete

**Expected:**
- `Terraform Init` and `Terraform Apply` steps both pass
- Navigate to the Azure Portal → Resource Group `opella-dev-eastus-rg`
- Confirm the `TestDeploy = pipeline-test` tag is present on resources

5. Clean up: remove the test tag, commit, push — confirm another deploy-dev runs and removes it

---

## Step 4 — Deploy Prod (manual workflow_dispatch)

**Goal:** Confirm prod only deploys on explicit manual trigger and not automatically.

### 4a — Confirm prod does not deploy on push

1. Review the workflow run from Step 3
2. Confirm `Deploy Prod` job was **skipped or not present** — it must never run on a push event

### 4b — Trigger prod deploy manually

1. Navigate to GitHub → **Actions** → **Terraform** workflow → **Run workflow**
2. Select branch: `master`
3. Select environment: `prod`
4. Click **Run workflow**

**Expected:**
- A new workflow run appears triggered by `workflow_dispatch`
- `Validate` job runs and passes
- `Deploy Prod` job starts after validate
- `Deploy Dev` job does **not** run (it is push-only)
- `Plan` job does **not** run (it is PR-only)
- `Terratest` job does **not** run (it is PR-only)

5. Wait for `Deploy Prod` to complete

**Expected:**
- `Terraform Init` and `Terraform Apply` steps both pass
- Navigate to the Azure Portal → Resource Group `opella-prod-eastus-rg`
- Confirm all expected resources exist: VNet, subnets, NSGs, Storage Account, VM, Public IP, NIC

### 4c — Optional: environment protection gate

If a required reviewer is configured on the `prod` GitHub Environment:

1. Trigger the workflow_dispatch as above
2. `Deploy Prod` should pause at **"Waiting for review"** before running
3. Navigate to the workflow run and approve it
4. Confirm the job proceeds after approval

---

## Pass Criteria Summary

| Test | Expected outcome |
|---|---|
| 1a Clean PR | Validate job green, Terratest green, all steps pass |
| 1b Fmt error on PR | Validate fails on Format step, plan + terratest jobs blocked |
| 2 Plan on PR | Both dev + prod plan jobs run, artifacts uploaded |
| 3 Push to master | Deploy Dev runs automatically, Deploy Prod and Terratest do not |
| 4a Push to master | Deploy Prod is absent from the run |
| 4b workflow_dispatch prod | Deploy Prod runs, Deploy Dev and Terratest do not |
| 4c Reviewer gate (optional) | Deploy Prod pauses for approval before applying |
| 5 Destroy (workflow_dispatch) | Environment destroyed after confirmation input matches |

---

## Step 5 — Destroy Environment (manual workflow_dispatch)

**Goal:** Confirm the destroy workflow tears down an environment safely.

1. Navigate to GitHub → **Actions** → **Destroy Environment** workflow → **Run workflow**
2. Select environment: `dev`
3. Type `dev` in the confirmation field
4. Click **Run workflow**

**Expected:**
- Job validates the confirmation input matches the environment
- `Terraform Init` and `Terraform Destroy` steps both pass
- All resources in the dev resource group are removed

### 5a — Confirm mismatched confirmation fails

1. Trigger the workflow with environment `dev` but type `prod` in the confirmation field

**Expected:**
- Job fails immediately at the **Validate confirmation** step
- No Terraform commands are executed

---

## Cleanup

After testing, destroy both environments to avoid Azure charges:

**Via GitHub Actions (recommended):**
- Actions → **Destroy Environment** → Run workflow → select environment → confirm

**Via local scripts:**
```bash
./scripts/apply-env.sh dev    # choose destroy at the prompt
./scripts/apply-env.sh prod   # choose destroy at the prompt
```
