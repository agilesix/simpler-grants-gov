import assert from "node:assert/strict";
import { test } from "node:test";

import { check } from "../index.ts";
import { rules } from "../rules.ts";
import { scan } from "../sgg.ts";

test("The same address instructions work in a single address and a repeated row", async (t) => {
  t.mock.property(rules.HELP001, "level", "warning");
  const rows = await scan("rr-key-person");
  const single = await scan("epa-key-contacts");
  for (const path of [
    "senior_key_persons[].address.state",
    "authorized_representative.address.zip_code",
  ]) {
    const row = [...rows, ...single].find(
      (r) => r.path === path && r.rule === "HELP001",
    );
    assert(row);
    assert.equal(row.status, "match");
    assert.deepEqual(row.actual, ["USA: UNITED STATES"]);
  }
  assert(
    (await scan("cd511")).some(
      (r) => r.status === "unknown" && r.path === "project_name",
    ),
  );
});

test("Extra conditions and unrelated blocks need review", (t) => {
  t.mock.property(rules.HELP001, "level", "warning");
  const claim = rules.HELP001.claims.find((c) => c.block === "types/address")!;
  const field = {
    form: "key-contacts",
    path: "key_contacts[].address.state",
    required: false,
    help: claim.suffix,
  };
  for (const candidate of [
    field,
    {
      ...field,
      blockIds: [claim.block!],
      help: "Required if the country is Canada. " + field.help,
    },
  ])
    assert.equal(check(candidate, () => assert.fail())[0].status, "unknown");
});

test("Compare only valid addresses on both sides of the requirement", async (t) => {
  t.mock.property(rules.HELP001, "level", "warning");
  const claim = rules.HELP001.claims.find((c) => c.block === "types/address")!;
  const state = async () =>
    (await scan("key-contacts")).find(
      (r) => r.path.endsWith(".state") && r.rule === "HELP001",
    )!;
  const us = claim.addresses!.find((a) => a.state !== undefined)!;
  const canada = claim.addresses!.find((a) => a.province !== undefined)!;
  t.mock.property(claim, "values", [canada.country]);
  const finding = await state();
  assert.equal(finding.status, "warning");
  assert.match(finding.message, /outside the choices in the matched condition/);
  t.mock.property(claim, "addresses", [canada]);
  assert.equal((await state()).status, "unknown");
  const samples = claim.addresses!;
  samples.push({ ...us, state: "Invalid" }, us);
  assert.equal((await state()).status, "unknown");
  samples.reverse();
  assert.equal((await state()).status, "unknown");
});
