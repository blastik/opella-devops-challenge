# File copied and tweak from personal code base.

#!/usr/bin/env bash
set -euo pipefail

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
  if "$@"; then
    green "  ✓ passed"
    ((PASS++)) || true
  else
    red "  ✗ failed"
    ((FAIL++)) || true
  fi
}

for module in "$MODULES_DIR"/*/; do
  name=$(basename "$module")
  bold "\n══════════════════════════════"
  bold " Module: $name"
  bold "══════════════════════════════"

  # auto-fix HCL formatting in place
  run_step "Format"   terraform fmt -recursive "$module"          
  
  # regenerate README between BEGIN/END_TF_DOCS markers
  run_step "Docs"     terraform-docs "$module"
  
  # download providers (required for validate)
  run_step "Init"     terraform -chdir="$module" init -backend=false -input=false -no-color > /dev/null
  
  # check HCL syntax, types, and references
  run_step "Validate" terraform -chdir="$module" validate -no-color

  # lint for deprecated args, naming, and Azure-specific rules
  run_step "Lint"     tflint --chdir="$module"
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
echo ""
bold "  If there are unstaged changes above, stage and commit them:"
echo "    git add ."
echo "    git commit -m 'your message'"
echo "    git push"

[ "$FAIL" -eq 0 ]
