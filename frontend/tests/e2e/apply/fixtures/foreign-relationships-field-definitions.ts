import { FormFillFieldDefinitions } from "tests/e2e/utils/common/types";
import { FORM_DEFAULTS } from "tests/e2e/utils/forms/form-defaults";
import { FieldError } from "tests/e2e/utils/forms/verify-form-errors-utils";

export const FOREIGN_RELATIONSHIPS_FORM_MATCHER =
  /Disclosure of Foreign Relationships/i;

/** Each disclosure question, by its key under `disclosures`, with its label. */
const QUESTIONS = {
  talent_recruitment:
    "1. Is any owner or covered individual of the applicant or awardee party to any malign foreign talent recruitment program",
  foreign_funding:
    "2. Is there a parent company, joint venture, or subsidiary, of the applicant or awardee that is based in or receives funding from, any foreign country of concern",
  foreign_owned:
    "3. Does the applicant or awardee have any current or pending contractual or financial obligation or other agreement specific to a business arrangement, or joint venture-like arrangement with an enterprise owned by a foreign state or any foreign entity",
  wholly_foreign_owned:
    "4. Is the applicant or awardee wholly owned in a foreign country",
  venture_capital:
    "5. Does the applicant or awardee have any venture capital or institutional investment",
  sales_transfers:
    "6. During the previous 5-year period, did the applicant or awardee have any technology licensing or intellectual property sales or transfers, to a foreign country of concern",
  related_foreign_business:
    "7. Is there any foreign business entity, offshore entity, or entity outside the United States related to the applicant or awardee",
  foreign_institution:
    "8. Does the applicant or awardee have an owner, officer, or covered individual that has a foreign affiliation with a research institution located in a foreign country of concern",
} as const;

type Question = keyof typeof QUESTIONS;

// A yes/no question renders one radio per answer, named by the field. A configured
// selector wins over the fill value, so each definition names the answer to click.
const radio = (id: string, value: string) => ({
  selector: `input[name="${id}"][value="${value}"]`,
  printTestId: id,
  type: "radiobutton" as const,
  field: id,
});

const answer = (question: Question, yes: boolean) =>
  radio(`disclosures--${question}--answer`, String(yes));

const details = (question: Question) => {
  const id = `disclosures--${question}--details`;
  return {
    selector: `#${id}`,
    printTestId: id,
    type: "textarea" as const,
    maxLength: 1000,
    field: id,
  };
};

// Answer Yes to question 1, with details, and Yes to question 5 with No to 5a, so the
// happy path fills both kinds of follow-up. Answer No to the rest.
// maxLength values sourced from:
// api/src/form_schema/forms/foreign_relationships_generated/1/0/json_schema.json
export const fieldDefinitionsForeignRelationships: FormFillFieldDefinitions = {
  organizationName: {
    testId: "organization_name",
    type: "text",
    field: "organization_name",
    maxLength: 60,
  },
  ein: { testId: "ein", type: "text", field: "ein", maxLength: 30 },
  talentRecruitment: answer("talent_recruitment", true),
  talentRecruitmentDetails: details("talent_recruitment"),
  foreignFunding: answer("foreign_funding", false),
  foreignOwned: answer("foreign_owned", false),
  whollyForeignOwned: answer("wholly_foreign_owned", false),
  ventureCapital: answer("venture_capital", true),
  foreignAffiliation: radio(
    "disclosures--venture_capital--foreign_affiliation",
    "No",
  ),
  salesTransfers: answer("sales_transfers", false),
  relatedForeignBusiness: answer("related_foreign_business", false),
  foreignInstitution: answer("foreign_institution", false),
};

export const FOREIGN_RELATIONSHIPS_FORM_CONFIG = {
  ...FORM_DEFAULTS,
  formName: "Disclosure of Foreign Relationships",
  fields: fieldDefinitionsForeignRelationships,
} as const;

const required = (fieldId: string, message: string): FieldError => ({
  fieldId,
  message: `${message} is required`,
});

// An empty save leaves out the disclosures, so each question's answer is missing. A
// question's label drops its question mark.
export const FOREIGN_RELATIONSHIPS_REQUIRED_FIELD_ERRORS: FieldError[] = [
  required("organization_name", "Applicant or awardee Name"),
  required("ein", "Applicant or awardee EIN (UEI if EIN is unavailable)"),
  ...Object.entries(QUESTIONS).map(([question, label]) =>
    required(`disclosures--${question}--answer`, label),
  ),
];
