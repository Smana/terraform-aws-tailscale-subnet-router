---
name: terraform-conventions
description: Four Terraform rules CI enforces in this repository - format before committing, pin providers pessimistically in versions.tf, regenerate the README inputs table after variables.tf changes, describe every output. Use when editing any .tf file, before committing.
metadata:
  maku-roles: "implementer"
---

# Terraform conventions for this module

Checklist for any change to a `.tf` file. CI runs the `.pre-commit-config.yaml` hooks through
`taskfile.yaml`; these four rules come from maintainers' lessons L-1, L-2, L-3 and L-5. The `terraform-fmt-validate`
and `module-interface` skills hold the detailed procedures; this one says when each applies.

## 1. Format before committing (L-1)

CI rejects unformatted files (hook `terraform_fmt`). Before every commit that touches a `.tf`
file, from the repository root:

```bash
terraform fmt -recursive
```

`-recursive` is required: it covers `examples/basic` and `examples/with_provider` as well as the
root. Use `tofu fmt -recursive` if only `tofu` is installed. Do not hand-format, and do not
commit formatting changes to files you did not otherwise touch. To check without rewriting, or
to also run `validate`, use `bash .agents/skills/terraform-fmt-validate/scripts/check.sh .`.

## 2. Pin every provider with a pessimistic constraint (L-2)

Every entry in `required_providers` in `versions.tf` has both `source` and a `version` using
`~>`, as the existing entries do (`~> 6.0` for aws, `~> 2.3` for cloudinit, `~> 3.2` for random).

- Never omit `version`, and never use `>=`, `>`, `!=` alone or `*`: those leave the provider open.
- Keep the constraint as coarse as the existing ones (major.minor), so Renovate (`renovate.json`)
  can bump it.
- A provider added to the root `versions.tf` is added to every example that needs it, and a new
  example gets its own `versions.tf` with the same pinning (see `examples/with_provider/versions.tf`).
- Adding a provider for a resource or data source in any `.tf` file without declaring it in
  `versions.tf` counts as an open provider.

## 3. Regenerate the README inputs table after changing variables (L-3)

After adding, renaming, removing or changing a variable in `variables.tf`, the **Inputs** table
in `README.md` (between `<!-- BEGIN_TF_DOCS -->` and `<!-- END_TF_DOCS -->`) must be regenerated.
`.terraform-docs.yml` configures it: markdown table, injected into `README.md`.

1. If `terraform-docs` is installed, run from the repository root:

   ```bash
   terraform-docs .
   ```

   Review `git diff README.md`: only the block between the markers should change.
2. If it is not installed (usual in the sandbox), do not skip the step: edit the rows by hand
   exactly as terraform-docs writes them, following the `module-interface` skill, then run
   `bash .agents/skills/module-interface/scripts/check-readme.sh .`.
3. Say in the pull request which of the two you did.

## 4. Describe every output (L-5)

Every `output` block in `outputs.tf` has a non-empty `description`, written like the existing
ones (a short noun phrase such as "ID of the Tailscale autoscaling group"). terraform-docs reads
that text for the README **Outputs** table, so a missing description gives an empty table cell.
After adding or changing an output, update the Outputs table in the same way as step 3.

## Do not

- Edit `.pre-commit-config.yaml`, `taskfile.yaml`, `.terraform-docs.yml` or `.github/workflows/`
  to make a check pass.
- Describe inputs or outputs anywhere in `README.md` outside the `BEGIN_TF_DOCS` block.
