import assert from "node:assert/strict";
import { afterEach, beforeEach, test } from "node:test";

import { check } from "../index.ts";
import { getRule, rules } from "../rules.ts";
import { scan } from "../sgg.ts";

// These tests edit the imported catalog in this test process only.
const original = structuredClone(rules);
beforeEach(() => {
  // Exercise the detectors even when the catalog calls for manual review.
  rules.HELP001.level = "warning";
  rules.HELP002.level = "suggestion";
  rules.CHOICE001.level = "suggestion";
  // The SBIR application type has eight radio buttons.
  Object.assign(rules.CHOICE002, {
    level: "suggestion",
    minChoices: 8,
    maxChoices: 17,
  });
});
afterEach(() => {
  Object.assign(rules, structuredClone(original));
});

const field = { ...rules.HELP001.example, required: false };

test("A new claim works even when it doesn't use the usual wording", () => {
  const suffix = "You must supply the ID for STTR or Both.";
  rules.HELP001.claims.push({
    form: field.form,
    suffix,
    values: ["STTR", "Both"],
  });
  rules.HELP001.level = "suggestion";
  const revised = { ...field, help: "Enter the partner ID. " + suffix };
  const [issue] = check(revised, () => ["STTR"]);
  assert.equal(issue.status, "suggestion");
  assert.deepEqual(issue.expected, ["STTR", "Both"]);
  assert.equal(check(revised, () => ["STTR", "Both"])[0].status, "match");
  assert.equal(check(revised, () => undefined)[0].status, "unknown");
  assert.deepEqual(
    check({ ...revised, form: "another" }, () => assert.fail()),
    [],
  );
  rules.HELP001.claims.at(-1)!.values = ["STTR"];
  assert.equal(check(revised, () => ["STTR"])[0].status, "match");
});

test("The catalog also controls which unsupported conditions and repeated sentences to flag", () => {
  const review = (help: string) =>
    check({ ...field, required: true, help }, () => assert.fail());
  rules.HELP001.reviewPhrases = ["mandatory when"];
  assert.deepEqual(review("Required when approved."), []);
  assert.equal(review("Mandatory when approved.")[0].status, "unknown");
  rules.HELP002.sentences.push("This is required.");
  assert.equal(review("This is required.")[0].status, rules.HELP002.level);
});

test("Manual rules are silent and automated findings use the catalog level", async () => {
  rules.HELP001.level = "manual";
  assert.deepEqual(
    check(field, () => assert.fail()),
    [],
  );
  for (const level of ["warning", "manual"]) {
    rules.HELP002.level = level;
    rules.CHOICE002.level = level;
    const rows = await scan(field.form);
    for (const id of ["HELP002", "CHOICE002"] as const) {
      const statuses = new Set(
        rows.filter((r) => r.rule === id).map((r) => r.status),
      );
      assert.deepEqual([...statuses], level === "manual" ? [] : [level]);
    }
  }
});

test("The rule page and CLI describe the cutoffs the scanner applies", async () => {
  const before = await scan(field.form);
  assert(before.some((r) => r.rule === "CHOICE002"));
  rules.CHOICE002.minChoices = 9;
  rules.CHOICE001.maxLabelLength = 32;
  assert.match(getRule("CHOICE002").limit, /9–17/);
  assert.match(getRule("CHOICE001").limit, /32 characters/);
  const rows = await scan(field.form);
  assert(!rows.some((r) => r.rule === "CHOICE002"));
});
