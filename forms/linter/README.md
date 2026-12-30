# Form rules

Use the [rule catalog](./rules.json) to review a form or explain why it differs from Grants.gov. The form library and the command line use the same rule IDs and examples. The guidance is proposed. Findings do not fail the build.

## Try a review

From `forms/` with Node 24 and the project dependencies installed, run

```sh
npm run compile
npm run lint:forms -- --list
npm run lint:forms -- --explain HELP001
npm run lint:forms -- sbir-sttr-information sf424 --source --all
```

SBIR/STTR question 13 asks for a research partner ID. The check omits the ID for each program choice and compares the result with the help text. The current rule should match for STTR and Both. The example shows what happens if a change accidentally drops Both.

For an address example, run `npm run lint:forms -- --source --all rr-key-person`. HELP001 checks the shared US requirement sentence on State and ZIP. It uses US and Canadian samples, first omitting one answer and then both. A match covers the first person in the sample. Different wording, including the ZIP+4 instruction, can go undetected.

Recompile after each TypeSpec edit. The scanner reads the last compiled forms. Omit the form IDs to scan all of them. Add `--base` with the site origin for clickable URLs. Use `node linter/cli.ts --json` for structured results. The optional TypeSpec location points to a field. Its parent model may hold the condition. Some fields have no unique location.

## Read a result

- A warning flags a possible problem. Reproduce it before changing the form.
- A suggestion asks you to check a design or wording choice in the preview. Preserve required agency wording.
- Unknown means the check needs human judgment. A match covers only the samples tried. Other phrasing can go undetected.

Use the [review skill](./skills/review-form-rules/SKILL.md) to work through the manual checks. A recorded difference can cite a rule to explain a decision. Only an explicit setting disables a check. Try `npm run lint:forms -- --config linter/test/settings.json sbir-sttr-information sf424` to see one rule disabled for one form, with its owner and reason. A bad configuration or unreadable artifact returns an error.

## Change a rule

Edit `rules.json` to change a warning to a suggestion or switch an existing check to manual review. The CLI and site read the same choice thresholds. Keep the two ranges separate so changing a dropdown to radio buttons cannot trigger the opposite advice.

For HELP001, a claim pairs a help text ending with the choices that require the answer. Scope it to a form or a shared question block. Address examples need a country on each side of the condition. An extra condition before the ending sends the field to manual review. HELP002 checks the listed sentences. Adding wording for an existing condition takes a catalog edit. A new kind of condition needs a way to test it with valid answers.

Run `npm run test:linter` to verify the examples and how changes to the catalog affect the results. Rebuild the site to see the updated guidance.

## Add a rule

Start with a before and after example in `rules.json`. Keep the rule manual until a test can distinguish the problem from a valid alternative. Add control checks in `controls.ts` and help text checks in `index.ts`. Keep form-specific sample preparation and validation in `sgg.ts`. Run `npm run check:linter` and `npm run test:linter` after compiling.

This workspace is private. It exports the rule reference and help checks. The SGG adapter uses the existing parity harness. The CLI can look up source locations, but it never edits a definition or an applicant's answers.
