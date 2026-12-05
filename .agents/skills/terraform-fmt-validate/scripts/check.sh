#!/usr/bin/env bash
# Usage: bash check.sh [repo-root]
# Mirrors the pre-commit terraform_fmt and terraform_validate hooks.
root="${1:-.}"
cd "$root" || exit 2

tf=$(command -v terraform || command -v tofu) || { echo "neither terraform nor tofu is installed" >&2; exit 2; }
status=0

echo "== $(basename "$tf") fmt -recursive -check"
"$tf" fmt -recursive -check -diff || status=1

dirs=$(find . -name '*.tf' -not -path '*/.terraform/*' -exec dirname {} \; | sort -u)
for d in $dirs; do
  echo "== validate $d"
  if ! (cd "$d" && "$tf" init -backend=false -input=false >/dev/null && "$tf" validate); then
    echo "FAILED: $d" >&2
    status=1
  fi
done

[ "$status" -eq 0 ] && echo "fmt and validate passed"
exit "$status"
