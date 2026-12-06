---
name: terraform-tflint
description: Run tflint with this repository's AWS ruleset before opening a pull request that adds or changes Terraform files. Use after editing .tf files, especially resource attributes, variable types, module calls, or unused declarations.
metadata:
  maku-roles: "implementer"
---

# Lint Terraform before a pull request

CI runs the `terraform_tflint` hook from `.pre-commit-config.yaml` through `task pre-commit`.
The hook uses `.tflint.hcl`, which enables `tflint-ruleset-aws` version 0.48.0 and sets
`call_module_type = "local"`. A change is not ready when only formatting and validation pass.

## Procedure

1. From the repository root, run:

   ```bash
   bash .agents/skills/terraform-tflint/scripts/check.sh .
   ```

   The script initializes the configured plugins, then lints the root and every directory under
   `examples/` that contains `.tf` files. It exits non-zero if any directory fails. It needs
   `tflint` on `PATH`; plugin initialization also needs network access on a new machine.
2. Fix every finding in the files responsible for it. Re-run the script after each group of
   fixes and finish with a clean run before committing.
3. If `tflint` is unavailable or plugin installation cannot reach the network, say explicitly in
   the pull request that the check could not run. Do not claim it passed.

## Fix findings without suppressing them

- Remove unused variables, locals, and data sources, or use them where intended. If removing a
  variable or output changes the module interface, also follow the `module-interface` skill.
- Correct invalid AWS resource arguments, unsupported values, and malformed ARNs or IAM policies
  rather than disabling the AWS rule.
- Add missing variable types and descriptions. Keep example module inputs consistent with the
  root module's declarations; local module calls are analyzed too.
- Fix deprecated or incorrect attribute usage in the resource that reports it, including in
  examples. Do not edit generated files or anything below `.terraform/`.
- Do not add rule disables, change `.tflint.hcl`, remove the pre-commit hook, or weaken CI to make
  a finding disappear. A narrow inline annotation requires a concrete justification and should not
  hide an issue introduced by the current change.

Do not run `task pre-commit` merely to lint: its `clean` dependency deletes Terraform working
directories and lock files. The script above runs only the tflint part of CI and does not modify
Terraform source files. After linting, still run the `terraform-fmt-validate` skill for changed
`.tf` files.
