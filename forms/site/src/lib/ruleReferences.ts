import { compareForm } from "@parity/comparison.ts";
import { getCollection } from "astro:content";

import type { Rule } from "../../../linter/rules.ts";
import type { FieldNode } from "../content.config";
import { checkSlug } from "../stores/formPage";
import { differences } from "./comparison";

type Reference = { label: string; href: string };
// Use the comparison sheet's accepted cells so stale records cannot create links.
export async function collectReferences() {
  const links = new Map<Rule, Reference[]>();
  for (const { data } of await getCollection("forms")) {
    const comparison = await compareForm<FieldNode>(data);
    for (const field of comparison?.fields ?? []) {
      if (!field.field.id) continue;
      for (const difference of differences(field)) {
        for (const rule of difference.cell.guidance ?? []) {
          const query = new URLSearchParams({
            field: field.field.id,
            tab: "findings",
            check: checkSlug(difference),
          });
          const refs = links.get(rule) ?? [];
          refs.push({
            label: data.title + " · " + field.field.label,
            href: "/forms/" + data.slug + "/?" + query,
          });
          links.set(rule, refs);
        }
      }
    }
  }
  return links;
}
