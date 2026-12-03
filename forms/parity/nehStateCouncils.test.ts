import { XMLParser } from "fast-xml-parser";
import { generateXml, type XmlMapping } from "form-library-xml/runtime";
import { expect, it } from "vitest";
import * as XLSX from "xlsx";

import { jsonSchemaFields } from "./harness/flatten/jsonSchema.ts";
import {
  loadFormSchema,
  loadPlans,
  loadXmlMapping,
  readSource,
} from "./harness/load.ts";

const slug = "supplementary-cover-sheet-for-neh-state-councils";

const dropdowns = [
  ["1-1", "project_director.major_field", "PDMajorField"],
  ["2-1", "institution.council", "OrganizationType"],
  ["3-2", "application.fields.primary", "ApplicationInfoGroup.ProjFieldCode"],
  [
    "3-3",
    "application.fields.secondary",
    "ApplicationInfoGroup.ProjFieldCode2",
  ],
  ["3-4", "application.fields.tertiary", "ApplicationInfoGroup.ProjFieldCode3"],
] as const;

it.each(dropdowns)(
  "maps the DAT choices for %s",
  async (id, answerPath, xmlPath) => {
    const datUrl = loadPlans().get(slug)?.dat_url;
    if (!datUrl) throw new Error("Missing NEH State Councils DAT");
    const workbook = XLSX.read(readSource(datUrl));
    const rows = XLSX.utils.sheet_to_json<string[]>(
      workbook.Sheets["Form DAT"],
      {
        header: 1,
        defval: "",
      },
    );
    const header = rows.find((row) => row[0] === "Field #");
    const column =
      header?.findIndex(
        (cell) => cell.replace(/\s+/g, " ") === "List of Values",
      ) ?? -1;
    const values = rows.find((row) => row[0] === id)?.[column];
    if (!values) throw new Error(`Missing DAT choices for ${id}`);
    const lines = values
      .split(/\r?\n/)
      .map((line) => line.trim())
      .filter(Boolean);
    const choices = lines.map((line) => {
      const choice = /^(\d+)\s*:\s*(.+?)\s*;?$/.exec(line);
      if (!choice)
        throw new Error(`Unrecognized DAT choice for ${id}: ${line}`);
      return choice;
    });
    expect(choices.length).toBeGreaterThan(0);

    const schema = await loadFormSchema(slug);
    expect(jsonSchemaFields(schema).get(answerPath)?.rules.enum).toEqual(
      choices.map(([, , label]) => label),
    );
    const mapping = loadXmlMapping(slug) as unknown as XmlMapping;
    const parser = new XMLParser({
      removeNSPrefix: true,
      parseTagValue: false,
    });
    const answerKeys = answerPath.split(".");
    const field = answerKeys.pop()!;
    for (const [, code, label] of choices) {
      const answers = structuredClone(schema.examples[0]);
      const section = answerKeys.reduce((value, key) => value[key], answers);
      section[field] = label;
      const xml = parser.parse(generateXml(mapping, answers));
      const root = xml.SupplementaryCoverSheetforNEHStateCouncils;
      const actual = xmlPath
        .split(".")
        .reduce((value, key) => value[key], root);
      expect(actual, label).toBe(code);
    }
  },
);
