import { FormFillFieldDefinitions } from "tests/e2e/utils/common/types";
import { FORM_DEFAULTS } from "tests/e2e/utils/forms/form-defaults";
import { FieldError } from "tests/e2e/utils/forms/verify-form-errors-utils";

export const HUD_DISCLOSURE_REPORT_FORM_MATCHER =
  /HUD Applicant\/Recipient Disclosure\/Update Report/i;

/** The field lists the specs add one entry to before filling the form. */
export const HUD_DISCLOSURE_REPORT_LISTS = [
  "other_government_assistance--sources",
  "interested_parties--organizations",
  "interested_parties--persons",
];

const SOURCE = "other_government_assistance--sources[0]";
const ORGANIZATION = "interested_parties--organizations[0]";
const PERSON = "interested_parties--persons[0]";

const text = (testId: string, maxLength?: number) => ({
  testId,
  type: "text" as const,
  field: testId,
  maxLength,
});

// A list entry's id has brackets, so find dropdowns by attribute.
const dropdown = (id: string) => ({
  selector: `[id="${id}"]`,
  printTestId: id,
  type: "dropdown" as const,
  field: id,
});

// A yes/no question renders one radio per answer, named by the field. A configured
// selector wins over the fill value, so the definition names the answer to click.
const yes = (id: string) => ({
  selector: `input[name="${id}"][value="true"]`,
  printTestId: id,
  type: "radiobutton" as const,
  field: id,
});

/** A U.S. address's fields, keyed `<prefix>Street1` and so on. */
const address = (prefix: string, path: string): FormFillFieldDefinitions => ({
  [`${prefix}Street1`]: text(`${path}--street1`, 55),
  [`${prefix}City`]: text(`${path}--city`, 35),
  [`${prefix}Country`]: dropdown(`${path}--country`),
  [`${prefix}State`]: dropdown(`${path}--state`),
  [`${prefix}ZipCode`]: text(`${path}--zip_code`, 30),
});

// maxLength values sourced from:
// api/src/form_schema/forms/hud_disclosure_report_generated/1/0/json_schema.json
export const fieldDefinitionsHUDDisclosureReport: FormFillFieldDefinitions = {
  reportType: dropdown("report_type"),
  applicantName: text("applicant--name", 60),
  ...address("applicant", "applicant--address"),
  applicantPhone: text("applicant--phone", 25),
  applicantEin: text("applicant--ein", 30),
  programName: text("project--program_name", 120),
  requestedAmount: text("project--requested_amount", 15),
  projectName: text("project--name", 60),
  ...address("project", "project--address"),
  specificProject: yes("thresholds--specific_project"),
  exceeds200000: yes("thresholds--exceeds200000"),
  sourceAgencyName: text(`${SOURCE}--agency_name`, 60),
  ...address("sourceAgency", `${SOURCE}--agency_address`),
  sourceType: text(`${SOURCE}--type`, 15),
  sourceAmount: text(`${SOURCE}--amount`, 15),
  sourceExpectedUse: text(`${SOURCE}--expected_use`, 80),
  organizationName: text(`${ORGANIZATION}--name`, 30),
  organizationParticipation: text(`${ORGANIZATION}--participation_type`, 120),
  organizationAmount: text(`${ORGANIZATION}--amount`, 15),
  organizationPercent: text(`${ORGANIZATION}--percent`, 6),
  personName: text(`${PERSON}--name`, 30),
  personCity: text(`${PERSON}--city`, 35),
  personParticipation: text(`${PERSON}--participation_type`, 120),
  personAmount: text(`${PERSON}--amount`, 15),
  personPercent: text(`${PERSON}--percent`, 6),
};

export const HUD_DISCLOSURE_REPORT_FORM_CONFIG = {
  ...FORM_DEFAULTS,
  formName: "HUD Applicant/Recipient Disclosure/Update Report",
  fields: fieldDefinitionsHUDDisclosureReport,
} as const;

const required = (fieldId: string, message: string): FieldError => ({
  fieldId,
  message: `${message} is required`,
});

// An empty save leaves out the applicant, project, and thresholds, so their errors come
// from the missing sections. A field whose parent has a title (Address) gets that title
// first, as does a threshold question (Threshold Determinations), whose label keeps the
// DAT's guidance. A field's layout label replaces its JSON Schema title.
const SPECIFIC_PROJECT =
  "Threshold Determinations 1. Are you applying for assistance for a specific project or activity These terms do not include formula grants, such as public housing operating subsidy or CDBG block grants. For further information see 24 CFR Sec. 4.3.";
const EXCEEDS_200000 =
  "Threshold Determinations 2. Have you received or do you expect to receive assistance within the jurisdiction of the Department (HUD), involving the project or activity in this application, in excess of $200,000 during this fiscal year (Oct. 1-Sep. 30) For further information, see 24 CFR 4.9.";

export const HUD_DISCLOSURE_REPORT_REQUIRED_FIELD_ERRORS: FieldError[] = [
  required("report_type", "Report Type"),
  required("applicant--name", "Applicant Name"),
  required("applicant--address--street1", "Address Street 1"),
  required("applicant--address--city", "Address City"),
  required("applicant--address--country", "Address Country"),
  required("applicant--phone", "Phone"),
  required("project--program_name", "3. HUD Program Name"),
  required(
    "project--requested_amount",
    "4. Amount of HUD Assistance Requested/Received",
  ),
  required("project--name", "Project Name"),
  required("project--address--street1", "Address Street 1"),
  required("project--address--city", "Address City"),
  required("project--address--country", "Address Country"),
  required("thresholds--specific_project", SPECIFIC_PROJECT),
  required("thresholds--exceeds200000", EXCEEDS_200000),
];
