---
name: tflint-check
description: Run tflint on this module with the repository's .tflint.hcl before opening a pull request that changes Terraform files.
metadata:
  maku-roles: "implementer"
---

# tflint check

This repository configures tflint in `.tflint.hcl`, and CI runs it through `task pre-commit`.

1. Run `tflint --init` once, then `tflint --recursive` from the repository root.
2. Fix every warning in the files you changed; leave unrelated warnings alone.
3. When tflint is not installed, say so in the pull request instead of skipping silently.

4. Run it again after every rebase.
5. Keep the fixes in the same commit as the change.

<!-- night check: isolation wait -->
