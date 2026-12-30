import assert from "node:assert/strict";
import { test } from "node:test";

import type { Finding } from "../index.ts";
import { locate } from "../locations.ts";

test("Repeated and single directors share the same field definitions", async () => {
  const rows: Finding[] = [
    "project_director.gender",
    "co_project_directors[].gender",
    "co_project_directors[].race[]",
    "project_director[].gender",
    "co_project_directors.gender",
    "co_project_directors[].gender[]",
    "co_project_directors[].race[].unknown",
    "co_project_directors[].unknown",
  ].map((path) => ({
    form: "research-related-personal-data",
    path,
    rule: "HELP001",
    status: "unknown",
    message: "",
    url: "",
  }));
  await locate(rows);
  const [single, repeated, list, ...unresolved] = rows;
  assert.match(single.location!, /fragments\.tsp:\d+$/);
  assert.equal(repeated.location, single.location);
  assert.match(list.location!, /fragments\.tsp:\d+$/);
  assert.notEqual(list.location, single.location);
  for (const row of unresolved) assert.equal(row.location, undefined, row.path);
});
