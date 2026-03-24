# File copied and tweak from personal code base.

#!/usr/bin/env bash
set -euo pipefail

log_file="validate.log" #validate-$(date +%Y%m%d-%H%M%S).log"
> "$log_file"

MODULES_DIR="$(dirname "$0")/modules"
PASS=0
FAIL=0

green() { echo -e "\033[0;32m$*\033[0m"; }
red()   { echo -e "\033[0;31m$*\033[0m"; }
bold()  { echo -e "\033[1m$*\033[0m"; }

run_step() {
  local label="$1"
  shift

  echo ""
  bold "▶ $label"

  # Create a temp file to capture command output
  local tmpfile
  tmpfile=$(mktemp)

  # Run the command, capture stdout/stderr
  if "$@" &> "$tmpfile"; then
    # Command succeeded
    green "  ✓ passed"
    ((PASS++)) || true
  else
    # Command failed
    red "  ✗ failed"
    ((FAIL++)) || true
    # Save the full output to the log before exiting
    cat "$tmpfile" | sed 's/\x1b\[[0-9;]*m//g' >>"$log_file"
    rm -f "$tmpfile"
    exit 1
  fi

  # Append command output (stripped of ANSI codes) to log
  cat "$tmpfile" | sed 's/\x1b\[[0-9;]*m//g' >>"$log_file"
  rm -f "$tmpfile"
}

for module in "$MODULES_DIR"/*/; do
  name=$(basename "$module")
  bold "\n══════════════════════════════"
  bold " Module: $name"
  bold "══════════════════════════════"

  # Critical steps (fail-fast)
  run_step "Format"  terraform fmt -recursive "$module"
  run_step "Init"     terraform -chdir="$module" init -backend=false -input=false -no-color
  run_step "Validate" terraform -chdir="$module" validate -no-color
  run_step "Lint"     tflint --chdir="$module"

  if [ -d "${module}test/fixture" ]; then
    if [ -n "${ARM_SUBSCRIPTION_ID:-}" ] && [ -n "${ARM_TENANT_ID:-}" ]; then
      run_step "Plan" bash -c "terraform -chdir='${module}test/fixture' init -input=false -no-color > /dev/null && terraform -chdir='${module}test/fixture' plan -input=false -no-color"
    else
      echo ""
      bold "▶ Plan"
      echo "  skipped — ARM_SUBSCRIPTION_ID/ARM_TENANT_ID not set (source .env to enable)"
    fi
  fi

  if [ -d "${module}test" ]; then
    if [ -n "${ARM_SUBSCRIPTION_ID:-}" ] && [ -n "${ARM_TENANT_ID:-}" ]; then
      run_step "Tests" bash -c "cd \"${module}test\" && go test -v -timeout 30m"
    else
      echo ""
      bold "▶ Tests"
      echo "  skipped — ARM_SUBSCRIPTION_ID/ARM_TENANT_ID not set (source .env to enable)"
    fi
  fi

  bold "▶ Terraform Docs"
  terraform-docs "$module"

done
echo ""
bold "══════════════════════════════"
green "  Passed: $PASS"
[ "$FAIL" -gt 0 ] && red "  Failed: $FAIL" || true
bold "══════════════════════════════"


# show git status so any files modified by fmt or terraform-docs are visible before commit
echo ""
bold "▶ Git Status"
git status

# run a local cleanup script if it exists (e.g. to delete NetworkWatcherRG if it was created by tests)
if [ -f "./cleanup.sh" ]; then
    echo ""
    bold "▶ Running cleanup script"
    bash ./cleanup.sh
else
    echo ""
    bold "▶ No cleanup script found, skipping"
fi

[ "$FAIL" -eq 0 ]
