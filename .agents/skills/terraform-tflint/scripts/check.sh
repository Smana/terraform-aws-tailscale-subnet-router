#!/usr/bin/env bash
set -uo pipefail

root=$(cd "${1:-.}" && pwd) || exit 2
config="$root/.tflint.hcl"

if ! command -v tflint >/dev/null 2>&1; then
  echo "tflint is not installed" >&2
  exit 2
fi
if [[ ! -f "$config" ]]; then
  echo "missing $config" >&2
  exit 2
fi

cd "$root" || exit 2
echo "== tflint --init"
tflint --init --config="$config" || exit $?

status=0
while IFS= read -r dir; do
  echo "== tflint $dir"
  if ! tflint --chdir="$dir" --config="$config"; then
    echo "FAILED: $dir" >&2
    status=1
  fi
done < <(find . -name '*.tf' -not -path '*/.terraform/*' -exec dirname {} \; | sort -u)

if [[ $status -eq 0 ]]; then
  echo "tflint passed"
fi
exit "$status"
