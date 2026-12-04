import { describe, expect, it } from "vitest";

import { loadFormValidator } from "../../../parity/harness/validate.ts";

const QUESTIONS = [
  "talent_recruitment",
  "foreign_funding",
  "foreign_owned",
  "wholly_foreign_owned",
  "sales_transfers",
  "related_foreign_business",
  "foreign_institution",
];

/** The example with nothing to disclose. */
async function noAnswers() {
  const { schema, validate } = await loadFormValidator("foreign-relationships");
  const sample = structuredClone(
    schema.examples.find(
      (example: { disclosures: { talent_recruitment: { answer: boolean } } }) =>
        !example.disclosures.talent_recruitment.answer,
    ),
  );
  expect(validate(sample), JSON.stringify(validate.errors)).toBe(true);
  return { sample, validate };
}

describe("Disclosure of Foreign Relationships", () => {
  it.each(QUESTIONS)("requires details when %s is Yes", async (question) => {
    const { sample, validate } = await noAnswers();
    sample.disclosures[question].answer = true;
    expect(validate(sample)).toBe(false);
    expect(validate.errors).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          instancePath: `/disclosures/${question}`,
          params: { missingProperty: "details" },
        }),
      ]),
    );

    sample.disclosures[question].details = "Details of the disclosure.";
    expect(validate(sample), JSON.stringify(validate.errors)).toBe(true);
  });

  it("requires question 5a when venture capital is Yes", async () => {
    const { sample, validate } = await noAnswers();
    sample.disclosures.venture_capital.answer = true;
    expect(validate(sample)).toBe(false);
    expect(validate.errors).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          instancePath: "/disclosures/venture_capital",
          params: { missingProperty: "foreign_affiliation" },
        }),
      ]),
    );

    sample.disclosures.venture_capital.foreign_affiliation = "No";
    expect(validate(sample), JSON.stringify(validate.errors)).toBe(true);
  });

  it.each(["Yes", "Unable to determine"])(
    "requires details when question 5a is %s",
    async (affiliation) => {
      const { sample, validate } = await noAnswers();
      sample.disclosures.venture_capital = {
        answer: true,
        foreign_affiliation: affiliation,
      };
      expect(validate(sample)).toBe(false);
      expect(validate.errors).toEqual(
        expect.arrayContaining([
          expect.objectContaining({
            instancePath: "/disclosures/venture_capital",
            params: { missingProperty: "details" },
          }),
        ]),
      );
    },
  );

  it("rejects details longer than 1,000 characters", async () => {
    const { sample, validate } = await noAnswers();
    sample.disclosures.foreign_funding = {
      answer: true,
      details: "x".repeat(1001),
    };
    expect(validate(sample)).toBe(false);
    expect(validate.errors).toEqual(
      expect.arrayContaining([
        expect.objectContaining({ keyword: "maxLength" }),
      ]),
    );
  });
});
