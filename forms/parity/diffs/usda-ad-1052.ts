import type { FormDiff, Recorded } from "../harness/model.ts";
import { SHARED_HELP } from "./common.ts";
import { sharedDat } from "./drug-free-workplace.ts";

const shared = sharedDat();

/** The fiscal year, an `xs:gYear` the form stores as four digits. */
const FISCAL_YEAR: Recorded = {
  category: "intentional",
  reason:
    "The XSD types the fiscal year as `xs:gYear`, which JSON Schema has no format for. The form stores it as a four-digit string, which is a valid `xs:gYear`.",
};

export const DIFF: FormDiff = {
  slug: "usda-ad-1052",
  dat: {
    differingLabels: {
      ...shared.differingLabels,
      "01-1": {
        category: "intentional",
        reason:
          "The DAT puts the fiscal year's field in the form's heading. The form shows the heading in the certification text and labels the field on its own.",
        plan: "Federal Fiscal Year",
        source:
          "Certification Regarding Drug-Free Workplace State and State Agencies, Federal Fiscal Year",
      },
    },
    differingHelp: {
      ...shared.differingHelp,
      "05-1": {
        ...SHARED_HELP,
        plan: "Enter the legal name of the organization.",
        source: "Enter the Organization Name. This field is required.",
      },
    },
    differingRules: {
      "03-09/maxLength": {
        plan: 30,
        source: 10,
        category: "upstream",
        reason:
          "The DAT limits the zip / postal code to 10 characters. The XSD's `AddressDataTypeV3` allows 30, and so does the form.",
      },
    },
  },
  xsd: {
    differingRules: {
      "FiscalYear/minLength": { plan: 4, source: null, ...FISCAL_YEAR },
      "FiscalYear/maxLength": { plan: 4, source: null, ...FISCAL_YEAR },
      "FiscalYear/pattern": {
        plan: "^[1-9][0-9]{3}$",
        source: null,
        ...FISCAL_YEAR,
      },
    },
  },
};
