import { FormFillFieldDefinitions } from "tests/e2e/utils/common/types";
import { FORM_DEFAULTS } from "tests/e2e/utils/forms/form-defaults";
import { FieldError } from "tests/e2e/utils/forms/verify-form-errors-utils";

export const USDA_AD_1052_FORM_MATCHER = /USDA AD-1052/i;

/** The field list the specs add one entry to before filling the form. */
export const USDA_AD_1052_PLACES = "places_of_performance";

const PLACE = `${USDA_AD_1052_PLACES}[0]`;
const NAME = "signer--name";

const text = (testId: string, maxLength?: number) => ({
  testId,
  type: "text" as const,
  field: testId,
  maxLength,
});

// A list entry's id has brackets, so find its dropdowns by attribute.
const dropdown = (id: string) => ({
  selector: `[id="${id}"]`,
  printTestId: id,
  type: "dropdown" as const,
  field: id,
});

// maxLength values sourced from:
// api/src/form_schema/forms/usda_ad_1052_generated/1/0/json_schema.json
export const fieldDefinitionsUSDAAD1052: FormFillFieldDefinitions = {
  fiscalYear: text("fiscal_year", 4),
  // A configured selector wins over the fill value, so the definition names the
  // answer to click.
  certificationType: {
    selector: 'input[name="certification_type"][value="Single State Agency"]',
    printTestId: "certification_type",
    type: "radiobutton",
    field: "certification_type",
  },
  street1: text(`${PLACE}--street1`, 55),
  street2: text(`${PLACE}--street2`, 55),
  city: text(`${PLACE}--city`, 35),
  county: text(`${PLACE}--county`, 30),
  country: dropdown(`${PLACE}--country`),
  state: dropdown(`${PLACE}--state`),
  zipCode: text(`${PLACE}--zip_code`, 30),
  workplacesNotIdentified: {
    selector: 'input[name="workplaces_not_identified"]',
    type: "checkbox",
    field: "workplaces_not_identified",
  },
  organizationName: text("organization_name", 60),
  projectName: text("project_name", 60),
  prefix: text(`${NAME}--prefix`, 10),
  firstName: text(`${NAME}--first_name`, 35),
  middleName: text(`${NAME}--middle_name`, 25),
  lastName: text(`${NAME}--last_name`, 60),
  suffix: text(`${NAME}--suffix`, 10),
  title: text("signer--title", 45),
};

export const USDA_AD_1052_FORM_CONFIG = {
  ...FORM_DEFAULTS,
  formName: "USDA AD-1052",
  fields: fieldDefinitionsUSDAAD1052,
} as const;

const required = (fieldId: string, message: string): FieldError => ({
  fieldId,
  message: `${message} is required`,
});

// An empty save leaves out the signer, so its errors come from the missing section. A
// name field gets "Name" first; the signer's title keeps its own label.
export const USDA_AD_1052_REQUIRED_FIELD_ERRORS: FieldError[] = [
  required("fiscal_year", "Federal Fiscal Year"),
  required("certification_type", "This certification is for a (check one)"),
  required("organization_name", "Organization Name"),
  required("project_name", "PR/Award Number or Project Name"),
  required(`${NAME}--first_name`, "Name First Name"),
  required(`${NAME}--last_name`, "Name Last Name"),
  required("signer--title", "Title"),
];
