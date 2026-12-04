import type { FormDiff } from "../harness/model.ts";

export const DIFF: FormDiff = {
  slug: "neh-institutional-profile",
  xml: "xml-mapping",
  dat: {
    differingHelp: {
      "1-11": {
        plan: "Indicate that this application is the first submitted by the organization to NEH. If you select this option, also indicate that this application is your organization's first to this NEH program.",
        source:
          "Indicate that this application is the first submitted by the organization to NEH. If you select this option, it will automatically indicate that this application is your organization's first to this NEH program.",
        category: "intentional",
        reason:
          "The applicant selects both boxes on their first NEH application. The DAT describes selecting the second box automatically.",
      },
    },
  },
  xsd: {
    differingRules: {
      "FullTimeStaff/enumType": {
        plan: null,
        source: "NEHInstitutionalProfile_Staff_DataType",
        category: "intentional",
        reason: "The plan lists the choices from the XSD staffing type.",
      },
      "PartTimeStaff/enumType": {
        plan: null,
        source: "NEHInstitutionalProfile_Staff_DataType",
        category: "intentional",
        reason: "The plan lists the choices from the XSD staffing type.",
      },
      "Volunteers/enumType": {
        plan: null,
        source: "NEHInstitutionalProfile_Staff_DataType",
        category: "intentional",
        reason: "The plan lists the choices from the XSD staffing type.",
      },
      "NewToAgency/enumType": {
        plan: null,
        source: "YesNoDataType",
        category: "intentional",
        reason:
          "The applicant sees a checkbox. The mapping writes the Grants.gov Yes/No values listed in the plan.",
      },
      "NewToProgram/enumType": {
        plan: null,
        source: "YesNoDataType",
        category: "intentional",
        reason:
          "The applicant sees a checkbox. The mapping writes the Grants.gov Yes/No values listed in the plan.",
      },
    },
  },
};
