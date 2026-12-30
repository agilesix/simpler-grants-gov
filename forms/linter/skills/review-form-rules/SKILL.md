---
name: review-form-rules
description: Review a Simpler.Grants.gov form definition or explain a recorded difference using the proposed form library rules. Use for checks of labels, numbering, choices and conditional help, and for manual review of form behavior.
---

Work from `forms/` with the project dependencies installed. Use the form plan's `spec_id` for commands. Its URL slug can differ.

1. Run `npm run compile` before checking a change. Stop if compilation fails. The scanner reads the last emitted artifacts.
2. Run `node linter/cli.ts --source --json <spec_id>`. Add `--base <preview-origin>` if there is a verified preview to link. A field location can point to a shared definition. Check the layout and parent conditions before proposing an edit.
3. For each relevant result, run `node linter/cli.ts --explain <rule_id>`. Check the source instructions and the actual preview. A warning needs a reproducible example. A suggestion is a design choice. For unknown or high-impact conditions, try each controlling choice with the answer omitted, blank and supplied. Inspect the Data tab and check the emitted rules with the existing validator in `parity/harness/validate.ts`. Report untested cases. A sample match covers only the cases exercised.
4. Run `node linter/cli.ts --list` to find related manual guidance. Review the applicant flow, including what happens when an earlier answer changes. Check focus in the preview. Verify Save, reopen and submitted XML separately in the application when relevant. Keep those results distinct from the preview.
5. Report the field, what the applicant does, what happens, the rule link and the smallest useful correction. Distinguish deliberate differences from new findings. A citation explains a difference. Only explicit configuration disables a check. Never infer approval to change agency wording or add an exception.
6. When asked to edit, recompile and repeat the same cases after the change. Preserve the existing parity checks and verify that the intended cases changed.
