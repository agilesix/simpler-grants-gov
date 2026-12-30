import { jsonSchemaFields } from "../parity/harness/flatten/jsonSchema.ts";
import { uiControls } from "../parity/harness/flatten/uiSchema.ts";
import { loadIndex, loadUiSchema } from "../parity/harness/load.ts";
import type { Json } from "../parity/harness/model.ts";
import { loadFormValidator } from "../parity/harness/validate.ts";
import { controlFindings } from "./controls.ts";
import { check, type Claim, type Config, type Finding } from "./index.ts";
import { rules, ruleUrl } from "./rules.ts";

// These examples cover only the program choices in SBIR/STTR. Seed the UEI
// by question identity so an encoded property name does not change the test.
function programExample(form: string, schema: Json) {
  if (form !== "sbir-sttr-information" || !schema.examples?.[0]?.program)
    return;
  const data = structuredClone(schema.examples[0]);
  data.program.appointment_and_minimum_effort_certified ??= true;
  data.program.small_business_and_institution_work_shares_certified ??= true;
  for (const field of loadIndex(form).fieldOccurrences) {
    if (field.responseRole || !field.blockIds?.includes("organization/uei"))
      continue;
    const [, parent, key, ...rest] = field.path.split("/");
    if (parent === "program" && key && !rest.length)
      data.program[key] ??= "AB12CD34EF56";
  }
  return data;
}

// Compare an isolated omission with an applicant who skips the other program's
// questions. Vary Q10 on Both to catch accidental dependencies on that answer.
function samplesForChoice(example: Json, choice: string) {
  const data = structuredClone(example);
  data.program.type = choice;
  const other = structuredClone(data);
  if (choice === "STTR") {
    delete other.program.phase_ii_awards_received;
    delete other.program.principal_investigator_primary_employment;
  } else if (choice === "SBIR") {
    other.program = {
      type: choice,
      phase_ii_awards_received: false,
      principal_investigator_primary_employment: true,
    };
  } else other.program.principal_investigator_primary_employment = true;
  return [data, other];
}

type Validator = Awaited<ReturnType<typeof loadFormValidator>>["validate"];

// A failure only counts when a valid sample becomes invalid for this exact
// missing property. If the samples disagree, leave the condition for review.
function requiredChoices(
  example: Json | undefined,
  validate: Validator,
  path: string,
  options: unknown,
  claim: Claim,
) {
  const [parent, key, ...rest] = path.split(".");
  if (
    !example ||
    parent !== "program" ||
    !key ||
    rest.length ||
    !Object.hasOwn(example.program, key) ||
    !Array.isArray(options) ||
    claim.values.some((v) => !options.includes(v))
  )
    return;
  const required: string[] = [];
  for (const choice of options) {
    let observed: boolean | undefined;
    for (const answers of samplesForChoice(example, choice)) {
      if (!validate(answers)) return;
      Reflect.deleteProperty(answers.program, key);
      const rejected = !validate(answers);
      if (
        rejected &&
        !validate.errors?.some(
          (e) =>
            e.instancePath === "/program" &&
            e.keyword === "required" &&
            e.params.missingProperty === key,
        )
      )
        return;
      if (observed !== undefined && observed !== rejected) return;
      observed = rejected;
    }
    if (observed) required.push(choice);
  }
  return required;
}

export async function scan(form: string, config?: Config) {
  const { schema, validate } = await loadFormValidator(form);
  const fields = jsonSchemaFields(schema);
  const example = programExample(form, schema);
  const options = fields.get("program.type")?.rules.enum;
  const results: Finding[] = [];
  for (const control of uiControls(loadUiSchema(form), fields)) {
    const { path, help } = control;
    const field = fields.get(path);
    if (!field) continue;
    for (const issue of controlFindings(control, field)) {
      if (config?.(form, issue.rule)) continue;
      results.push({
        ...issue,
        form,
        url: ruleUrl(issue.rule),
        status:
          rules[issue.rule].level === "warning" ? "warning" : "suggestion",
      });
    }
    results.push(
      ...check(
        { form, path, help: help ?? "", required: field.required === "yes" },
        (claim) => requiredChoices(example, validate, path, options, claim),
        config,
      ),
    );
  }
  return results;
}
