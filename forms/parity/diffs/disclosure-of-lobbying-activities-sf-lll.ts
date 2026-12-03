import type { FormDiff, Pinned, Recorded } from "../harness/model.ts";

const addressHeading: Recorded = {
  category: "upstream",
  reason:
    "The DAT labels the address group as a field. Only its individual address parts have XSD elements.",
};

const filingRole: Recorded = {
  category: "intentional",
  reason: "The XML derives the repeated reporting role from one filer answer.",
};

const excludesAttributes: Recorded = {
  category: "intentional",
  reason:
    "The mapping emits the role attribute. The mapping comparison checks element values only.",
};

const datRow = {
  plan: 10,
  source: 1,
  category: "upstream",
  reason:
    "The DAT describes one reusable lobbyist row. The enclosing XSD list allows ten individuals.",
} satisfies Pinned;

const yearRules = (plan: Pinned["plan"]): Pinned => ({
  plan,
  source: null,
  category: "intentional",
  reason:
    "The four-digit text input preserves the source year without exposing a date or timezone.",
});

const codeType = (source: string): Pinned => ({
  plan: null,
  source,
  category: "intentional",
  reason: "The form plan lists the permitted code values directly.",
});

const zipBusinessRule = {
  plan: 10,
  source: 30,
  category: "upstream",
  reason:
    "The DAT’s ZIP business rule caps the input at 10 characters, although its maximum-length column and the XSD allow 30.",
} satisfies Pinned;

const atSubmission = {
  plan: "yes",
  source: "no",
  category: "intentional",
  reason:
    "SGG supplies this value on submission. It can be absent while the applicant edits the form.",
} satisfies Pinned;

export const DIFF: FormDiff = {
  slug: "disclosure-of-lobbying-activities-sf-lll",
  xml: "xml-mapping",
  wording: {
    labels: {
      category: "intentional",
      reason:
        "Use the form's section context and plain field labels. The DAT embeds paper numbering and asterisks in individual labels.",
    },
    help: {
      category: "intentional",
      reason:
        "Use shared identity and address help, with role and filing instructions where the answer differs. The DAT repeats the role and requiredness in individual tips.",
    },
  },
  dat: {
    absentFromPlan: {
      "04-05": addressHeading,
      "05-2": addressHeading,
      "10-a-07": addressHeading,
      "10-b-07": addressHeading,
    },
    outOfOrder: {
      "04-03": {
        category: "intentional",
        reason:
          "The optional tier is grouped with the subawardee's prime organization details.",
      },
      "11-01": {
        category: "intentional",
        reason:
          "The submission-provided signature is grouped with the submission-provided date.",
      },
    },
    differingRules: {
      "03-5/maxLength": {
        plan: null,
        source: 4,
        category: "upstream",
        reason:
          "The DAT's maximum is the number 4. The field offers integer choices from 1 to 4.",
      },
      "04-03/maxLength": {
        plan: null,
        source: 99,
        category: "upstream",
        reason:
          "The DAT's maximum 99 applies to the integer value, not to the length of a string.",
      },
      "09-0/maxLength": {
        plan: 15,
        source: 999999999999.99,
        category: "upstream",
        reason:
          "The DAT value represents a dollar amount rather than character length. The XSD provides the decimal wire facets.",
      },
      "04-10/maxLength": zipBusinessRule,
      "05-7/maxLength": zipBusinessRule,
      "10-a-12/maxLength": zipBusinessRule,
      "10-b-12/maxLength": zipBusinessRule,
      "10-b-02/maxOccurs": datRow,
      "10-b-03/maxOccurs": datRow,
      "10-b-04/maxOccurs": datRow,
      "10-b-05/maxOccurs": datRow,
      "10-b-06/maxOccurs": datRow,
      "10-b-08/maxOccurs": datRow,
      "10-b-09/maxOccurs": datRow,
      "10-b-10/maxOccurs": datRow,
      "10-b-11/maxOccurs": datRow,
      "10-b-12/maxOccurs": datRow,
    },
  },
  xsd: {
    absentFromPlan: {
      "ReportEntity/@ReportEntityType": filingRole,
      "ReportEntity/ReportEntityIsPrime": filingRole,
      "ReportEntity/PrimeIfSubawardee/EntityType": filingRole,
      "ReportEntity/Tier/@ReportEntityType": filingRole,
    },
    differingRules: {
      "ReportType/enumType": codeType("ReportDataType"),
      "ReportEntity/ReportingEntity/EntityType/enumType": codeType(
        "ReportEntityDataType",
      ),
      "ReportEntity/ReportingEntity/Address/State/enumType": codeType(
        "StateCodeDataTypeV3",
      ),
      "ReportEntity/PrimeIfSubawardee/Address/State/enumType": codeType(
        "StateCodeDataTypeV3",
      ),
      "LobbyingRegistrant/Address/State/enumType": codeType(
        "StateCodeDataTypeV3",
      ),
      "IndividualsPerformingServices/Individual/Address/State/enumType":
        codeType("StateCodeDataTypeV3"),
      "MaterialChangeSupplement/MaterialChangeYear/minLength": yearRules(4),
      "MaterialChangeSupplement/MaterialChangeYear/maxLength": yearRules(4),
      "MaterialChangeSupplement/MaterialChangeYear/pattern":
        yearRules("^[1-9][0-9]{3}$"),
      "AwardAmount/pattern": {
        plan: "^\\d{1,12}([.]\\d{2})?$",
        source: null,
        category: "intentional",
        reason:
          "The DAT and handwritten form limit the nonnegative amount to 12 whole digits and two cents when supplied. Reuse the exact money input without floating point rounding.",
      },
      "AwardAmount/maxLength": {
        plan: 15,
        source: null,
        category: "intentional",
        reason:
          "The shared amount field fits 12 whole digits, decimal point and two cents.",
      },
      "ReportEntity/ReportingEntity/Address/ZipPostalCode/maxLength":
        zipBusinessRule,
      "ReportEntity/PrimeIfSubawardee/Address/ZipPostalCode/maxLength":
        zipBusinessRule,
      "LobbyingRegistrant/Address/ZipPostalCode/maxLength": zipBusinessRule,
      "IndividualsPerformingServices/Individual/Address/ZipPostalCode/maxLength":
        zipBusinessRule,
    },
  },
  jsonSchema: {
    differingRules: {
      "submission.signature/required": atSubmission,
      "submission.date/required": atSubmission,
    },
  },
  xmlMapping: {
    absentFromPlan: {
      "reporting.classification -> ReportEntity/ReportEntityIsPrime":
        filingRole,
      "reporting.classification -> ReportEntity/PrimeIfSubawardee/EntityType":
        filingRole,
    },
  },
  xmlMappingVsXsd: {
    absentFromPlan: {
      "ReportEntity/@ReportEntityType": excludesAttributes,
      "ReportEntity/Tier/@ReportEntityType": excludesAttributes,
    },
  },
};
