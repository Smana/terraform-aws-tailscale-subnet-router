---
name: terraform-fmt-validate
description: Run terraform fmt and terraform validate the way this repository's CI does (pre-commit terraform_fmt and terraform_validate). Use before opening a pull request that changes any .tf file, in the root module or under examples/.
metadata:
  maku-roles: "implementer"
---

# Formatting and validating Terraform before a pull request

CI (`.github/workflows/ci.yaml`) runs `task pre-commit`, defined in `taskfile.yaml`. That runs
every hook of `.pre-commit-config.yaml` in the `pre-commit-terraform` Docker image, pinned to
the same version as the hooks. The README's "CI" section says the same. Two of those hooks are
fmt and validate:

- `terraform_fmt`: runs `terraform fmt` and rewrites files that are not canonical.
- `terraform_validate`: runs `terraform init -backend=false` then `terraform validate` in
  **every directory that contains `.tf` files**: the repository root and each directory under
  `examples/` (`examples/basic`, `examples/with_provider`). Validating only the root is not enough.

## Procedure

1. Do not run `task pre-commit` in your sandbox: it needs Docker and `sudo`, and its `clean`
   dependency deletes every Terraform working directory and lock file. Run the
   checks directly instead:

   ```bash
   bash .agents/skills/terraform-fmt-validate/scripts/check.sh .
   ```

   The script runs `terraform fmt -recursive -check -diff`, then `init -backend=false` and
   `validate` in the root and each `examples/*` directory. It prints a line per step and exits
   non-zero on any failure. It uses `tofu` if `terraform` is not installed (the README uses
   `tofu`), and exits 2 if neither exists.
2. If fmt reports files, fix them with `terraform fmt -recursive` from the repository root and
   re-run the check. Do not hand-format; do not reformat files you did not change.
3. If validate fails in an example, the cause is usually a changed or renamed variable or
   output of the root module that the example's `main.tf` still uses. Update the example.
   `init` for the examples downloads registry modules, so it needs network access; a failure
   at `init` with a download error is an environment problem, not a code problem. Say so in the
   pull request rather than altering the code.
4. If neither binary is available, say in the pull request that fmt and validate were not run
   and that CI will run them. Do not claim they passed.
5. Leave no residue: Terraform's working directories and lock files are git-ignored (see `.gitignore`), but check
   `git status` before committing and delete any generated file that is not.

## Not covered here

`terraform_docs` (README tables; see the `module-interface` skill), `terraform_trivy`
(`.trivyignore`) and `terraform_tflint` (`.tflint.hcl`) also run in CI and need their own tools.
Do not edit `.pre-commit-config.yaml`, `taskfile.yaml` or `.github/workflows/` to make a check pass.
