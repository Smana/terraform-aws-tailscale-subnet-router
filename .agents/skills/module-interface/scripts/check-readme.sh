#!/usr/bin/env bash
# check-readme.sh [repo-dir]: every root variable and output has a README row, and no row is stale.
set -euo pipefail
dir=${1:-.}
readme="$dir/README.md"
[[ -f $readme ]] || { echo "check-readme: no README.md in $dir" >&2; exit 2; }

declared() { # kind: variable|output
  sed -n -E "s/^$1[[:space:]]+\"([A-Za-z0-9_-]+)\".*/\1/p" "$dir"/*.tf | sort -u
}
documented() { # prefix: input|output
  sed -n -E "s/.*<a name=\"$1_([A-Za-z0-9_-]+)\"><\/a>.*/\1/p" "$readme" | sort -u
}

status=0
for pair in variable:input output:output; do
  kind=${pair%%:*} prefix=${pair##*:}
  missing=$(comm -23 <(declared "$kind") <(documented "$prefix"))
  stale=$(comm -13 <(declared "$kind") <(documented "$prefix"))
  for n in $missing; do echo "missing README row: $kind \"$n\""; status=1; done
  for n in $stale; do echo "stale README row: $prefix \"$n\" has no $kind"; status=1; done
done
[[ $status == 0 ]] && echo "check-readme: README inputs and outputs match variables.tf and outputs.tf"
exit $status
