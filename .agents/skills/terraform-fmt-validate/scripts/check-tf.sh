#!/usr/bin/env bash
# check-tf.sh [fix]: terraform fmt and validate on the root module and each example, as pre-commit does.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 2
tf=$(command -v terraform || command -v tofu) || { echo "check-tf: neither terraform nor tofu is installed" >&2; exit 2; }

status=0
if [[ ${1:-} == fix ]]; then
  "$tf" fmt -recursive || status=1
fi
"$tf" fmt -recursive -check -diff || { echo "check-tf: fmt needs changes (rerun with: fix)"; status=1; }

while IFS= read -r dir; do
  echo "== validate $dir"
  ( cd "$dir" && "$tf" init -backend=false -input=false >/dev/null && "$tf" validate ) || { echo "check-tf: validate failed in $dir"; status=1; }
done < <(find . -name '*.tf' -not -path '*/.terraform/*' -not -path './.git/*' -exec dirname {} \; | sort -u)
exit $status
