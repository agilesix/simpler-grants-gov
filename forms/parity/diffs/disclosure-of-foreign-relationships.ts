import type { FormDiff, Pinned, Recorded } from "../harness/model.ts";

/** An answer Grants.gov copies from another form in the package, which the applicant enters here. */
const FORWARD_POPULATED: Recorded = {
  category: "intentional",
  reason:
    "Grants.gov copies this answer from the SF-424 (R&R). The API has no rule that does that yet (#13670), so the applicant enters it, with the question bank's help.",
};

/** A question whose DAT help repeats its label. */
const REPEATS_LABEL: Recorded = {
  category: "intentional",
  reason:
    "The DAT's help repeats the question, which is already the label. The form's help says how to answer instead.",
};

/** The DAT help of each disclosure question and its details, which repeats the label. */
const QUESTIONS: Record<string, string> = {
  "5-1":
    "Is any owner or covered individual of the applicant or awardee party to any malign foreign talent recruitment program?",
  "5-1-3":
    "If yes, disclose the first and last name of each owner or covered individual, identify their role (i.e., owner or covered individual), and the malign foreign talent recruitment program.",
  "5-2":
    "Is there a parent company, joint venture, or subsidiary, of the applicant or awardee that is based in or receives funding from, any foreign country of concern?",
  "5-2-3":
    "If yes, disclose the name, full address, applicant or awardee relationships (i.e., parent company, joint venture, or subsidiary) of each entity based in, or funded by, any foreign country of concern.",
  "5-3":
    "Does the applicant or awardee have any current or pending contractual or financial obligation or other agreement specific to a business arrangement, or joint venture-like arrangement with an enterprise owned by a foreign state or any foreign entity?",
  "5-3-3":
    "If yes, disclose the name of each enterprise or foreign entity, type of obligation, agreement, or arrangement (i.e., contractual, financial, or other), description of obligation, agreement, or arrangement, and the foreign state(s) and/or the country of the foreign entity (or entities).",
  "5-4": "Is the applicant or awardee wholly owned in a foreign country?",
  "5-4-3": "If yes, disclose the foreign country.",
  "5-5":
    "Does the applicant or awardee have any venture capital or institutional investment?",
  "5-5-4":
    "Does the investing entity have a general partner or any other individual holding a leadership role who has a foreign affiliation with any foreign country of concern?",
  "5-5-4-4":
    "If yes or unable to determine, disclose the venture capital or institutional investing entity’s name, the percentage of ownership obtained by the investing entity, and the type of investment (i.e., equity, debt, or combination of equity and debt).",
  "5-6":
    "During the previous 5-year period, did the applicant or awardee have any technology licensing or intellectual property sales or transfers, to a foreign country of concern?",
  "5-6-3":
    "If yes, disclose the name, address, and country, of the institution or entity that licensed, purchased, or received the technology or intellectual property.",
  "5-7":
    "Is there any foreign business entity, offshore entity, or entity outside the United States related to the applicant or awardee?",
  "5-7-3":
    "If yes, disclose the entity name, relationship type (i.e., foreign business entity, offshore entity, entity outside the United States), description of the relationship to the applicant or awardee, and entity address and country.",
  "5-8":
    "Does the applicant or awardee have an owner, officer, or covered individual that has a foreign affiliation with a research institution located in a foreign country of concern?",
  "5-8-3":
    "If yes, disclose the first and last name of each owner, officer, or covered individual that has a foreign affiliation with a foreign country of concern, identify their role (i.e., owner, officer, or covered individual), and the name of the foreign research institution and the foreign country of concern where it is located.",
};

/** The form's help for each row in `QUESTIONS`. */
const helpFor = (row: string): string => {
  if (row === "5-5-4") return "Required if you answered Yes to question 5.";
  if (row === "5-5-4-4")
    return "Required if you answered Yes or Unable to determine to question 5a. Enter up to 1,000 characters.";
  return row.split("-").length === 3
    ? "Required if you answered Yes. Enter up to 1,000 characters."
    : "Select Yes or No.";
};

const questionHelp: Record<string, Pinned> = Object.fromEntries(
  Object.entries(QUESTIONS).map(([row, source]) => [
    row,
    { ...REPEATS_LABEL, plan: helpFor(row), source },
  ]),
);

/** Question 5a's answers, which the form stores as shown. */
const AFFILIATION_CODES: Recorded = {
  category: "intentional",
  reason:
    "The form stores question 5a's answer as shown (Yes, No, Unable to determine). The XML mapping's $match writes the XSD's codes (Y: Yes, N: No, Unable to determine).",
};

export const DIFF: FormDiff = {
  slug: "disclosure-of-foreign-relationships",
  dat: {
    differingHelp: {
      "3-0": {
        ...FORWARD_POPULATED,
        plan: "Enter the legal name of the organization.",
        source: "Pre-populated from the SF424 (R & R). This field is required.",
      },
      "3-1": {
        ...FORWARD_POPULATED,
        plan: "Enter the Employer Identification Number (EIN), or the UEI if there is no EIN.",
        source:
          "Pre-populated from the Application cover sheet. This field is required.",
      },
      ...questionHelp,
    },
  },
  xsd: {
    differingRules: {
      "ForeignAffiliation/enumType": {
        ...AFFILIATION_CODES,
        plan: null,
        source: "ForeignAffiliationDataType",
      },
    },
  },
  jsonSchemaVsXsd: {
    differingRules: {
      "disclosures.venture_capital.foreign_affiliation/enum": {
        ...AFFILIATION_CODES,
        plan: ["Yes", "No", "Unable to determine"],
        source: ["Y: Yes", "N: No", "Unable to determine"],
      },
    },
  },
};
