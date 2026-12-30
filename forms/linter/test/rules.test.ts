import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

import { DIFF } from "../../parity/diffs/sbir-sttr-information.ts";
import { uiControls } from "../../parity/harness/flatten/uiSchema.ts";
import { loadFormValidator } from "../../parity/harness/validate.ts";
import { check, settings, type Finding } from "../index.ts";
import { getRule, guidelines, ruleIds, rules, type Rule } from "../rules.ts";
import { scan } from "../sgg.ts";

const sbir = "sbir-sttr-information";
const run = (...args: string[]) =>
  execFileSync(process.execPath, ["linter/cli.ts", ...args], {
    cwd: fileURLToPath(new URL("../../", import.meta.url)),
    encoding: "utf8",
  });
test("The cited DAT wording triggers advice and the recorded replacement does not", async (t) => {
  t.mock.property(rules.HELP002, "level", "suggestion");
  const entry = DIFF.dat!.differingHelp!["F-03-1"];
  const ex = rules.HELP002.example;
  assert.equal(entry.guidance, "HELP002");
  assert.equal(entry.source, ex.before);
  assert.equal(entry.plan, ex.after);
  const evaluate = (help: string) =>
    check({ ...ex, help, required: true }, () => assert.fail());
  assert.equal(evaluate(ex.before)[0].status, rules.HELP002.level);
  assert.deepEqual(evaluate(ex.after), []);
  assert(!(await scan(sbir)).some((r) => r.path === ex.path));
});
test("The example flags a missing choice and never treats an unsupported case as a success", (t) => {
  t.mock.property(rules.HELP001, "level", "warning");
  const field = { ...rules.HELP001.example, required: false };
  const [row] = check(field, () => ["STTR"]);
  assert.deepEqual(
    [row.rule, row.path, row.status, row.expected, row.actual, row.message],
    [
      "HELP001",
      "program.research_partner_uei",
      rules.HELP001.level,
      ["STTR", "Both"],
      ["STTR"],
      "Omitting this answer still passed for Both.",
    ],
  );
  assert.equal(check(field, () => undefined)[0].status, "unknown");
  assert.equal(
    check({ ...field, help: "Required if approved." }, () => assert.fail())[0]
      .status,
    "unknown",
  );
  assert.equal(
    check(field, () => ["STTR", "SBIR", "Both"])[0].status,
    rules.HELP001.level,
  );
  assert.equal(check(field, () => ["Both", "STTR"])[0].status, "match");
});
test("Each guideline has examples and only implemented checks appear as automated", () => {
  const rows = Object.entries(rules);
  assert.deepEqual(
    [...new Set(rows.map(([, r]) => r.guideline))].sort(),
    Object.keys(guidelines).map(Number),
  );
  const implemented: Rule[] = [
    "CHOICE001",
    "CHOICE002",
    "HELP001",
    "HELP002",
    "LABEL001",
    "LABEL002",
    "NUM001",
  ];
  for (const id of ruleIds)
    if (rules[id].level !== "manual") assert(implemented.includes(id), id);
});
test("The CLI explains all rules using the same examples as the reference", () => {
  for (const id of ruleIds) {
    const r = getRule(id);
    const out = run("--explain", id);
    for (const s of [
      r.why,
      r.action,
      ...r.labels,
      r.example.before,
      r.example.after,
      r.example.note,
      r.example.message,
      r.limit,
      "/rules/" + id + "/",
    ])
      assert(out.includes(s), s);
  }
});
test("Settings reject ambiguous input and skip the disabled detector", (t) => {
  t.mock.property(rules.HELP001, "level", "warning");
  const s = {
    form: sbir,
    rule: "HELP001",
    owner: "Example",
    reason: "Case under discussion",
  };
  for (const patch of [
    { form: "typo" },
    { owner: " " },
    { rule: ["HELP001"] },
    { rule: "toString" },
    { reason: "" },
    { field: "*" },
  ])
    assert.throws(() => settings([{ ...s, ...patch }], [sbir]));
  assert.throws(
    () => settings([s, { ...s, reason: "another" }], [sbir]),
    /Duplicate/,
  );
  const config = settings([s], [sbir]);
  assert.deepEqual(
    check(
      { ...rules.HELP001.example, required: false },
      () => assert.fail(),
      config,
    ),
    [],
  );
});
test("Disabling one check on one form retains the other checks and forms", () => {
  const args = ["--json", "--base", "http://127.0.0.1:9165/", sbir, "sf424"];
  const configured = () =>
    run("--config", "linter/test/settings.json", ...args);
  if (rules.HELP002.level === "manual")
    return assert.throws(configured, /automated rule/);
  const baseline: Finding[] = JSON.parse(run(...args));
  const rows: Finding[] = JSON.parse(configured());
  const disabled = rows.filter((r) => r.status === "disabled");
  assert.equal(disabled.length, 1);
  assert.equal(disabled[0].setting?.owner, "Example editor");
  assert.equal(disabled[0].path, "*");
  const targeted = (r: Finding) => r.form === sbir && r.rule === "HELP002";
  assert(baseline.some(targeted));
  assert(targeted(disabled[0]));
  assert.deepEqual(
    rows.filter((r) => r.status !== "disabled"),
    baseline.filter((r) => !targeted(r)),
  );
  assert(
    rows.some(
      (r) =>
        r.form === "sf424" &&
        r.path === "certification.agree" &&
        r.status === rules.HELP002.level &&
        r.url === "http://127.0.0.1:9165/rules/HELP002/",
    ),
  );
});
test("Check omitted, empty and valid IDs for all three program choices", async () => {
  const { schema, validate } = await loadFormValidator(sbir);
  for (const [kind, required] of [
    ["SBIR", false],
    ["STTR", true],
    ["Both", true],
  ] as const) {
    for (const entry of ["missing", "blank", "valid"]) {
      const a = structuredClone(schema.examples[0]);

      a.program.type = kind;
      if (required)
        Object.assign(a.program, {
          appointment_and_minimum_effort_certified: true,
          small_business_and_institution_work_shares_certified: true,
        });
      if (kind === "STTR") {
        delete a.program.phase_ii_awards_received;
        delete a.program.principal_investigator_primary_employment;
      }
      const obj = a.program;
      const field = "research_partner_uei";
      if (entry !== "missing")
        obj[field] = entry === "blank" ? "" : "AB12CD34EF56";
      const pass = validate(a);
      assert.equal(
        pass,
        entry === "valid" || (entry === "missing" && !required),
        `${kind} with ${entry} research partner UEI`,
      );
      if (!pass)
        assert(
          validate.errors?.some((e) =>
            entry === "missing"
              ? e.keyword === "required" && e.params.missingProperty === field
              : e.keyword === "minLength" &&
                e.instancePath.endsWith("/" + field),
          ),
        );
    }
  }
});

test("A second control for one answer cannot mask the first control’s help", (t) => {
  t.mock.property(rules.HELP001, "level", "warning");
  const field = { ...rules.HELP001.example, required: false };
  const control = {
    type: "Control",
    scope: "#/properties/program/properties/research_partner_uei",
  };
  const elements = [
    { ...control, options: { description: field.help } },
    control,
  ];
  const rows = uiControls({ elements }, new Map()).flatMap(({ path, help }) =>
    check({ ...field, path, help: help ?? "" }, () => ["STTR"]),
  );
  assert.deepEqual(
    rows.map((r) => [r.path, r.status]),
    [[field.path, rules.HELP001.level]],
  );
});
