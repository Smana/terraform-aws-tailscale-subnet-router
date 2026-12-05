---
name: variable-descriptions
description: Check that every Terraform variable has a clear description and that the README Inputs table shows the same text. Use when adding or editing a variable's description in variables.tf, or when asked to review or audit variable descriptions.
metadata:
  maku-roles: "implementer"
---

# Checking Terraform variable descriptions

Descriptions in `variables.tf` are the only documentation callers get for an input: the README
Inputs table between `<!-- BEGIN_TF_DOCS -->` and `<!-- END_TF_DOCS -->` is generated from them
by terraform-docs (`.terraform-docs.yml`), and `terraform_docs` runs in CI via
`.pre-commit-config.yaml`. The `module-interface` skill covers adding, renaming and removing
variables and the README row shape; this skill covers only the quality of the description text.
The repository has no rule on description wording, so the conventions below come from the existing
`variables.tf`.

## Procedure

1. Run the check from the repository root:

   ```bash
   python3 .agents/skills/variable-descriptions/scripts/check.py .
   ```

   It reads the root `*.tf` files and `README.md` only (not `examples/`). It exits 1 and prints
   an `error:` line for each variable that has no description, an empty or placeholder one
   (`TODO`, `TBD`, the variable's own name), a one-word one, a description that is not a single
   quoted string (interpolation or heredoc, which terraform-docs may render differently), or a
   README Inputs row whose text differs from `variables.tf`. `warning:` lines do not fail.
2. For each variable you added or changed, write the description so that it:
   - says what the input controls, not its type or its name restated ("Autoscaling configuration"
     is the weakest description already accepted here; do better);
   - is one sentence, starts with a capital letter, has no trailing detail that belongs in the
     README prose;
   - states the behaviour of a non-obvious default or empty value, as `tailscale_version` does
     ("Latest version is used if not set.");
   - mentions the unit, format or allowed values when the type does not show them (CIDR blocks,
     IDs, a map of lists);
   - for a `validation` block, agrees with its `error_message`;
   - never contains a real or example secret, especially on `sensitive = true` variables such as
     `auth_key`.
   Put the `description` before `type` and `default`, as in most existing variables.
3. Copy the new description into the README Inputs row by hand (terraform-docs is not in the
   sandbox), escaping `_` as `\_` and keeping rows sorted; then run
   `bash /workspace/skills/module-interface/scripts/check-readme.sh .` and the step 1 check again.
   Both must exit 0.
4. Fix only variables you touched. Existing warnings (for example the lowercase
   `resources_to_tag` description) are not part of your change unless the task asks for a
   cleanup; mention them in the pull request instead.
5. If the task is an audit, report each failing variable and the proposed text rather than
   rewriting everything, unless asked to fix them.

## Do not

- Edit the README outside the `BEGIN_TF_DOCS` / `END_TF_DOCS` block.
- Change a variable's `type`, `default` or `validation` while fixing its description.
- Edit `.pre-commit-config.yaml`, `.terraform-docs.yml` or `.github/workflows/` to make the
  check pass.
