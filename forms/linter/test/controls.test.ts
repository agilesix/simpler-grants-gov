import assert from "node:assert/strict";
import { test } from "node:test";

import { jsonSchemaFields } from "../../parity/harness/flatten/jsonSchema.ts";
import { uiControls } from "../../parity/harness/flatten/uiSchema.ts";
import type { Json } from "../../parity/harness/model.ts";
import { controlFindings } from "../controls.ts";
import { rules } from "../rules.ts";

const control = { type: "Control", scope: "#/properties/answer" };
function check(label: unknown, field: Json = {}, options: Json = {}) {
  const fields = jsonSchemaFields({
    properties: { answer: { type: "string", ...field } },
  });
  const [item] = uiControls({ ...control, label, options }, fields);
  return controlFindings(item, fields.get(item.path)!).map((f) => f.rule);
}

test("The documented item labels identify the exact issue and clear when corrected", () => {
  for (const id of ["NUM001", "LABEL002"] as const) {
    const { before, after } = rules[id].example;
    assert.deepEqual(check(before), [id]);
    assert.deepEqual(check(after), []);
  }
});

test("Numbering requires two identical leading markers, not a decimal or an inline reference", () => {
  for (const label of [
    "4c. 4c. Tracking ID",
    "4.c. 4.c. Tracking ID",
    "4. 4. Tracking ID",
  ])
    assert.deepEqual(check(label), ["NUM001"]);
  for (const label of [
    "4c. Tracking ID",
    "4. 4.5 hours",
    "4. See item 4.",
    "4a. 4b. Tracking IDs",
  ])
    assert.deepEqual(check(label), []);
});
test("Distinguish suppressed and number-only labels from title and property fallback", () => {
  for (const label of [false, { show: false }, "", "  "])
    assert.deepEqual(check(label, { title: "Title" }), ["LABEL001"]);
  for (const label of ["4c.", "15", "(15)", { text: "4.c." }])
    assert.deepEqual(check(label), ["LABEL002"]);
  assert.deepEqual(check(undefined, { title: "4c." }), ["LABEL002"]);
  assert.deepEqual(check("ID", { title: "4c." }), []);
  assert.deepEqual(check(undefined), []);
  assert.deepEqual(check(false, { title: "Title" }, { widget: "Radio" }), []);
});
test("Use each control's label and keep its repeated path", () => {
  const fields = jsonSchemaFields({
    properties: {
      rows: {
        type: "array",
        items: { properties: { answer: { type: "string", title: "Answer" } } },
      },
    },
  });
  const ui = {
    type: "Control",
    scope: "#/properties/rows",
    options: {
      detail: {
        type: "VerticalLayout",
        elements: [
          { ...control, label: "1." },
          { ...control, label: "Name" },
        ],
      },
    },
  };
  assert.deepEqual(
    uiControls(ui, fields)
      .flatMap((c) => controlFindings(c, fields.get(c.path)!))
      .map((f) => [f.rule, f.path]),
    [["LABEL002", "rows[].answer"]],
  );
});
const choice = (n: number, widget?: string) =>
  check(
    "Role",
    { enum: Array.from({ length: n }, (_, i) => "Role " + i) },
    { widget },
  );
test("A single short enum defaults to a dropdown. Exclude read-only controls, long options, lists and implicit checkboxes", () => {
  const { minChoices, maxChoices } = rules.CHOICE001;
  assert.deepEqual(choice(minChoices - 1), []);
  assert.deepEqual(choice(minChoices), ["CHOICE001"]);
  assert.deepEqual(choice(maxChoices, "Select"), ["CHOICE001"]);
  assert.deepEqual(choice(maxChoices + 1, "Select"), []);
  assert.deepEqual(choice(3, "MultiSelect"), []);
  assert.deepEqual(check("Role", { enum: ["A", "B"] }, { readonly: true }), []);
  const max = rules.CHOICE001.maxLabelLength;
  assert.deepEqual(check("Role", { enum: ["A", "B".repeat(max)] }), [
    "CHOICE001",
  ]);
  assert.deepEqual(check("Role", { enum: ["A", "B".repeat(max + 1)] }), []);
  assert.deepEqual(
    check("Role", {
      type: "array",
      items: { type: "string", enum: ["A", "B"] },
    }),
    [],
  );
  assert.deepEqual(check("Agree", { type: "boolean" }), []);
  assert.deepEqual(check("Agree", { enum: ["Y: Yes", "N: No"] }), [
    "CHOICE001",
  ]);
});
test("Only radio groups in the configured range get a dropdown suggestion", () => {
  const { minChoices, maxChoices } = rules.CHOICE002;
  assert.deepEqual(choice(minChoices - 1, "Radio"), []);
  assert.deepEqual(choice(minChoices, "Radio"), ["CHOICE002"]);
  assert.deepEqual(choice(maxChoices, "LegacyRadio"), ["CHOICE002"]);
  assert.deepEqual(choice(maxChoices + 1, "Radio"), []);
});

test("Switching controls must not trigger the opposite suggestion", () => {
  const { CHOICE001: short, CHOICE002: medium } = rules;
  assert(short.minChoices <= short.maxChoices);
  assert(short.maxChoices < medium.minChoices);
  assert(medium.minChoices <= medium.maxChoices);
});
