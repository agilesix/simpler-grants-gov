import { describe, expect, it } from "vitest";

import { loadFormValidator } from "../../../parity/harness/validate.ts";

/** The prime's initial filing example, which needs no material change or prime. */
async function primeFiling() {
  const { schema, validate } = await loadFormValidator("sflll");
  const sample = structuredClone(
    schema.examples.find(
      (example: { reporting_entity: { entity_type: string } }) =>
        example.reporting_entity.entity_type === "Prime",
    ),
  );
  expect(validate(sample), JSON.stringify(validate.errors)).toBe(true);
  return { sample, validate };
}

describe("SF-LLL", () => {
  it("requires the material change details for a material change report", async () => {
    const { sample, validate } = await primeFiling();
    sample.report.type = "Material Change";
    expect(validate(sample)).toBe(false);
    expect(validate.errors).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          instancePath: "/report",
          params: { missingProperty: "material_change" },
        }),
      ]),
    );

    sample.report.material_change = {
      year: "2027",
      quarter: 3,
      last_report_date: "2027-04-01",
    };
    expect(validate(sample), JSON.stringify(validate.errors)).toBe(true);
  });

  it("requires the prime when the reporting entity is a subawardee", async () => {
    const { sample, validate } = await primeFiling();
    sample.reporting_entity.entity_type = "Subawardee";
    expect(validate(sample)).toBe(false);
    expect(validate.errors).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          instancePath: "/reporting_entity",
          params: { missingProperty: "prime" },
        }),
      ]),
    );
  });

  it.each([0, 5])("rejects quarter %s", async (quarter) => {
    const { sample, validate } = await primeFiling();
    sample.report = {
      type: "Material Change",
      material_change: {
        year: "2027",
        quarter,
        last_report_date: "2027-04-01",
      },
    };
    expect(validate(sample)).toBe(false);
  });

  it("requires at least one individual performing services", async () => {
    const { sample, validate } = await primeFiling();
    sample.individuals_performing_services = [];
    expect(validate(sample)).toBe(false);
  });
});
