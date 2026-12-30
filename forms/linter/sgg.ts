import { jsonSchemaFields } from "../parity/harness/flatten/jsonSchema.ts";
import { uiControls } from "../parity/harness/flatten/uiSchema.ts";
import { loadIndex, loadUiSchema } from "../parity/harness/load.ts";
import { fromPointer, type Json } from "../parity/harness/model.ts";
import { loadFormValidator } from "../parity/harness/validate.ts";
import { controlFindings } from "./controls.ts";
import {
  activeLevel,
  check,
  type Claim,
  type Config,
  type Finding,
} from "./index.ts";
import { ruleUrl } from "./rules.ts";

// These examples cover only the program choices in SBIR/STTR. Seed the UEI
// by question identity so an encoded property name does not change the test.
function programExample(form: string, schema: Json, index: Json) {
  if (form !== "sbir-sttr-information" || !schema.examples?.[0]?.program)
    return;
  const data = structuredClone(schema.examples[0]);
  data.program.appointment_and_minimum_effort_certified ??= true;
  data.program.small_business_and_institution_work_shares_certified ??= true;
  for (const field of index.fieldOccurrences) {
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

// Start from a valid example, then omit the answer. Count only errors for
// that property. If another answer changes the result, leave it for review.
function requiredChoices(
  example: Json | undefined,
  validate: Validator,
  path: string,
  programTypes: unknown,
  { addresses, values }: Claim,
) {
  const parts = path.replaceAll("[]", ".0").split(".");
  const key = parts.pop()!;
  const pointer = "/" + parts.join("/");
  const parent = (data: Json) =>
    parts.reduce<Json>((node, part) => node?.[part], data);
  if (!example || !parent(example)) return;

  const samples = new Map<string, Json[]>();
  if (addresses) {
    if (
      !Object.hasOwn(parent(example), "country") ||
      (key !== "state" && key !== "zip_code")
    )
      return;
    for (const address of addresses) {
      const answers = structuredClone(example);
      const row = parent(answers);
      delete row.state;
      delete row.province;
      delete row.zip_code;
      Object.assign(row, address);
      samples.set(address.country, [
        ...(samples.get(address.country) ?? []),
        answers,
      ]);
    }
  } else {
    if (
      pointer !== "/program" ||
      !Object.hasOwn(example.program, key) ||
      !Array.isArray(programTypes)
    )
      return;
    for (const type of programTypes)
      samples.set(type, samplesForChoice(example, type));
  }
  // A conditional check needs examples on both sides of the condition.
  if (
    !values.length ||
    values.some((v) => !samples.has(v)) ||
    samples.size <= values.length
  )
    return;

  const missing = () =>
    validate.errors?.some(
      (e) =>
        e.instancePath === pointer &&
        e.keyword === "required" &&
        e.params.missingProperty === key,
    ) ?? false;
  const required: string[] = [];
  for (const [choice, cases] of samples) {
    let observed: boolean | undefined;
    for (const answers of cases) {
      if (!validate(answers)) return;
      const row = parent(answers);
      delete row[key];
      const rejected = !validate(answers);
      if (rejected && !missing()) return;
      if (observed !== undefined && observed !== rejected) return;
      observed = rejected;
      if (addresses) {
        // Two fields can require each other yet allow both to be skipped.
        delete row.state;
        delete row.zip_code;
        validate(answers);
        if (missing() !== rejected) return;
      }
    }
    if (observed) required.push(choice);
  }
  return required;
}

export async function scan(form: string, config?: Config) {
  const { schema, validate } = await loadFormValidator(form);
  const fields = jsonSchemaFields(schema);
  const index = loadIndex(form);
  const blocks = new Map<string, string[]>();
  for (const field of index.fieldOccurrences)
    blocks.set(fromPointer(field.path), field.blockIds);
  const example = programExample(form, schema, index);
  const options = fields.get("program.type")?.rules.enum;
  const results: Finding[] = [];
  for (const control of uiControls(loadUiSchema(form), fields)) {
    const { path, help } = control;
    const field = fields.get(path);
    if (!field) continue;
    for (const issue of controlFindings(control, field)) {
      const status = activeLevel(form, issue.rule, config);
      if (!status) continue;
      results.push({
        ...issue,
        form,
        url: ruleUrl(issue.rule),
        status,
      });
    }
    results.push(
      ...check(
        {
          form,
          path,
          blockIds: blocks.get(path),
          help: help ?? "",
          required: field.required === "yes",
        },
        (claim) =>
          requiredChoices(
            claim.addresses ? schema.examples?.[0] : example,
            validate,
            path,
            options,
            claim,
          ),
        config,
      ),
    );
  }
  return results;
}
