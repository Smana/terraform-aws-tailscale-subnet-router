---
name: terraform-fmt-validate
description: Run terraform fmt and terraform validate on the root module and each example the way this repository's pre-commit CI does. Use before opening a pull request that changes any .tf file, or when the CI "Terraform CI" check fails on fmt or validate.
metadata:
  maku-roles: "implementer"
---

# Terraform fmt and validate before a pull request

CI (`.github/workflows/ci.yaml`) runs `task pre-commit`, defined in `taskfile.yaml`. That task
runs every hook of `.pre-commit-config.yaml` with run -a inside the
`ghcr.io/antonbabenko/pre-commit-terraform` Docker image. The hooks that matter here are
`terraform_fmt` and `terraform_validate`; `terraform_docs`, `terraform_trivy` and
`terraform_tflint` run in the same job (README table rules: skill `module-interface`).
The README's "CI" section only says to run `task pre-commit`.

## What the hooks do

- `terraform_fmt`: terraform fmt with no extra flags, so it rewrites files. CI fails when
  the hook changes any file, so a file that needs formatting fails the check.
- `terraform_validate`: terraform init -backend=false, then terraform validate, in every
  directory that holds `.tf` files: the repository root, `examples/basic` and
  `examples/with_provider`. Validating only the root misses broken examples, which call the
  module through a relative source.

## Steps

1. Finish your `.tf` edits first.
2. If `docker` works and you can use `sudo`, run `task pre-commit` from the repository root.
   Its `clean` dependency runs `sudo xargs rm` on every .terraform directory and
   .terraform.lock.hcl file (both are gitignored). It needs network access to pull the image
   and providers.
3. Otherwise, in a sandbox without Docker or `task`, run the script, which repeats the two
   hooks with `terraform` (or `tofu`, which the README uses, if `terraform` is missing):

   ```bash
   bash .agents/skills/terraform-fmt-validate/scripts/check-tf.sh        # check only
   bash .agents/skills/terraform-fmt-validate/scripts/check-tf.sh fix    # rewrite files, then check
   ```

   It exits 0 when formatting is clean and every directory validates, 1 when a check fails,
   and 2 when neither `terraform` nor `tofu` is installed.
4. Fix what it reports and rerun until it exits 0. Commit the files `fix` rewrote.
5. If it exits 2, or `init` cannot download providers, say so in the pull request. Never
   claim fmt or validate passed when you did not run them.
6. Do not commit the .terraform directory or its lock file; `.gitignore` already excludes them.

## Do not

- Pass check-only results off as the CI run: CI also runs docs, trivy and tflint, and the
  script does not.
- Edit `.pre-commit-config.yaml`, `taskfile.yaml` or `.github/workflows/` to make a check pass.
- Add `.trivyignore` or `.tflint.hcl` entries to silence findings that this skill does not cover.
