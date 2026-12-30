import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { parseArgs } from "node:util";

import { FORMS_ROOT } from "../parity/harness/load.ts";
import { disabledRules, settings, type Finding } from "./index.ts";
import { getRule, guidelines, isRule, ruleIds, ruleUrl } from "./rules.ts";
import { scan } from "./sgg.ts";

async function main() {
  const { values: o, positionals } = parseArgs({
    allowPositionals: true,
    options: {
      explain: { type: "string" },
      config: { type: "string" },
      source: { type: "boolean" },
      json: { type: "boolean" },
      all: { type: "boolean" },
      list: { type: "boolean" },
      base: { type: "string" },
    },
  });
  const url = (path: string) => (o.base ? new URL(path, o.base).href : path);
  if (o.list) {
    const list = ruleIds.map((id) => {
      const { title, level, guideline } = getRule(id);
      return { id, title, level, guideline, url: url(ruleUrl(id)) };
    });
    if (o.json) console.log(JSON.stringify(list, null, 2));
    else
      for (const row of list)
        console.log(row.id, row.level, row.title, row.url);
    return;
  }
  if (o.explain !== undefined) {
    if (!isRule(o.explain)) throw Error("Unknown rule " + o.explain);
    const rule = getRule(o.explain),
      ex = rule.example;
    console.log(
      [
        o.explain + " · " + rule.title,
        "Proposed · " +
          (rule.level === "manual"
            ? "Manual review"
            : "Automated " + rule.level) +
          " · " +
          guidelines[rule.guideline],
        rule.why,
        ex.label,
        ex.note,
        ex.message,
        rule.labels[0] + "\n" + ex.before,
        rule.labels[1] + "\n" + ex.after,
        rule.action,
        rule.limit,
        url(ruleUrl(o.explain)),
      ].join("\n\n"),
    );
    return;
  }
  const forms = readdirSync(join(FORMS_ROOT, "dist/canonical/forms"), {
    withFileTypes: true,
  })
    .filter((f) => f.isDirectory())
    .map((f) => f.name)
    .sort();
  if (!forms.length) throw Error("Compile the form library first.");
  const config = settings(
    o.config ? JSON.parse(readFileSync(o.config, "utf8")) : [],
    forms,
  );
  const rows: Finding[] = [];
  for (const id of positionals.length ? positionals : forms) {
    if (!forms.includes(id)) throw Error("Unknown compiled form " + id);
    rows.push(...disabledRules(id, config), ...(await scan(id, config)));
  }
  if (o.source) await (await import("./locations.ts")).locate(rows);
  for (const r of rows) r.url = url(r.url);
  if (o.json) {
    console.log(JSON.stringify(rows, null, 2));
    return;
  }
  for (const r of rows)
    if (o.all || r.status !== "match")
      console.log(
        r.status,
        r.rule,
        r.form,
        r.path,
        r.location ?? "",
        r.setting ? r.setting.owner + " — " + r.setting.reason : r.message,
        r.url,
      );
  console.log(
    ["warning", "suggestion", "unknown", "match", "disabled"]
      .map((k) => k + " " + rows.filter((r) => r.status === k).length)
      .join(" · "),
  );
}
main().catch((e) => {
  console.error(e.message);
  process.exitCode = 1;
});
