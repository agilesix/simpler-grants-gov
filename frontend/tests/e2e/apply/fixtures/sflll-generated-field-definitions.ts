import { FormFillFieldDefinitions } from "tests/e2e/utils/common/types";
import { FORM_DEFAULTS } from "tests/e2e/utils/forms/form-defaults";
import { FieldError } from "tests/e2e/utils/forms/verify-form-errors-utils";

export const SFLLL_GENERATED_FORM_MATCHER =
  /Disclosure of Lobbying Activities \(SF-LLL\)/i;

/** The field lists the specs fill one entry of before filling the form. */
export const SFLLL_GENERATED_LISTS = ["individuals_performing_services"];

const INDIVIDUAL = "individuals_performing_services[0]";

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

/** A U.S. address's fields, keyed `<prefix>Street1` and so on. */
const address = (prefix: string, path: string): FormFillFieldDefinitions => ({
  [`${prefix}Street1`]: text(`${path}--street1`, 55),
  [`${prefix}City`]: text(`${path}--city`, 35),
  [`${prefix}State`]: dropdown(`${path}--state`),
  [`${prefix}ZipCode`]: text(`${path}--zip_code`, 10),
});

/** A person's name fields, keyed `<prefix>FirstName` and so on. */
const name = (prefix: string, path: string): FormFillFieldDefinitions => ({
  [`${prefix}FirstName`]: text(`${path}--first_name`, 35),
  [`${prefix}LastName`]: text(`${path}--last_name`, 60),
});

// maxLength values sourced from:
// api/src/form_schema/forms/sflll_generated/1/0/json_schema.json
// The happy path files a prime's initial filing, so the material change and prime
// sections stay unanswered.
export const fieldDefinitionsSFLLLGenerated: FormFillFieldDefinitions = {
  federalActionType: dropdown("federal_action--type"),
  federalActionStatus: dropdown("federal_action--status"),
  reportType: dropdown("report--type"),
  entityType: dropdown("reporting_entity--entity_type"),
  awardeeName: text("reporting_entity--awardee--name", 60),
  ...address("awardee", "reporting_entity--awardee--address"),
  awardeeDistrict: text("reporting_entity--awardee--congressional_district", 6),
  federalAgency: text("federal_agency", 40),
  federalActionNumber: text("federal_action_number", 110),
  awardAmount: text("award_amount", 15),
  ...name("registrant", "lobbying_registrant--name"),
  ...address("registrant", "lobbying_registrant--address"),
  ...name("individual", `${INDIVIDUAL}--name`),
  ...address("individual", `${INDIVIDUAL}--address`),
  ...name("signer", "signer--name"),
  signerTitle: text("signer--title", 45),
  signerTelephone: text("signer--telephone", 25),
};

export const SFLLL_GENERATED_FORM_CONFIG = {
  ...FORM_DEFAULTS,
  formName: "Disclosure of Lobbying Activities (SF-LLL)",
  fields: fieldDefinitionsSFLLLGenerated,
} as const;

const required = (fieldId: string, message: string): FieldError => ({
  fieldId,
  message: `${message} is required`,
});

const IN_INDIVIDUAL =
  "in Individual Performing Services (including address if different from No. 10a), Entry 1";

// After an empty save, the choices post "" and the other sections post empty objects, so
// the page lists only the fields the form always requires: the hand-written SF-LLL's 14, in
// its order. A field whose parent has a title (Name, Address) gets that title first.
const requiredFieldErrors = (inIndividual: string): FieldError[] => [
  required("federal_action--type", "Type of Federal Action"),
  required("federal_action--status", "Status of Federal Action"),
  required("report--type", "Report Type"),
  required("reporting_entity--entity_type", "Reporting Entity"),
  required("reporting_entity--awardee--name", "Name"),
  required("reporting_entity--awardee--address--street1", "Address Street 1"),
  required("reporting_entity--awardee--address--city", "Address City"),
  required("federal_agency", "Federal Department/Agency"),
  required("lobbying_registrant--name--first_name", "Name First Name"),
  required("lobbying_registrant--name--last_name", "Name Last Name"),
  required(`${INDIVIDUAL}--name--first_name`, `First Name${inIndividual}`),
  required(`${INDIVIDUAL}--name--last_name`, `Last Name${inIndividual}`),
  required("signer--name--first_name", "Name First Name"),
  required("signer--name--last_name", "Name Last Name"),
];

// Inline, an individual's error sits inside its list entry, so it names only the field.
export const SFLLL_GENERATED_REQUIRED_FIELD_ERRORS = requiredFieldErrors("");

// The alert names the list and the entry too.
export const SFLLL_GENERATED_ALERT_ERRORS = requiredFieldErrors(
  ` ${IN_INDIVIDUAL}`,
);
