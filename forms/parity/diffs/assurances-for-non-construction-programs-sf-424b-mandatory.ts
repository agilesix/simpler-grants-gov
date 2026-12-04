import type { FormDiff } from "../harness/model.ts";

export const DIFF: FormDiff = {
  slug: "assurances-for-non-construction-programs-sf-424b-mandatory",
  xml: "xml-mapping",
  xsdRoot: "Assurances",
  dat: {
    differingLabels: {
      "19-0": {
        plan: "Signature",
        source: "SIGNATURE OF AUTHORIZED CERTIFYING OFFICIAL",
        category: "intentional",
        reason:
          "Reuse the shared signature label and guidance for the value supplied at submission.",
      },
      "19-1": {
        plan: "Title of certifying official",
        source: "TITLE",
        category: "intentional",
        reason:
          "In this organizational package, the saved cover supplies this value and the applicant cannot edit it here.",
      },
    },
    differingHelp: {
      "19-0": {
        plan: "The signer's name, completed upon submission.",
        source: "Completed on submission to Grants.gov.",
        category: "intentional",
        reason:
          "Reuse the shared signature label and guidance for the value supplied at submission.",
      },
      "19-1": {
        plan: "The application cover supplies the certifying official’s title.",
        source:
          "Enter the title of the official certifying that the applicant organization will comply with the requirements set forth in this assurance form. This field is required.",
        category: "intentional",
        reason:
          "In this organizational package, the saved cover supplies this value and the applicant cannot edit it here.",
      },
      "19-2": {
        plan: "The application cover supplies the applicant organization’s name.",
        source:
          "Enter the name of the applicant organization. This field is required.",
        category: "intentional",
        reason:
          "In this organizational package, the saved cover supplies this value and the applicant cannot edit it here.",
      },
    },
  },
  xsd: {
    differingRules: {
      "AuthorizedRepresentative/RepresentativeTitle/required": {
        plan: "yes",
        source: "no",
        category: "upstream",
        reason:
          "The DAT requires this value from the organizational cover. The XSD makes the element optional.",
      },
      "ApplicantOrganizationName/required": {
        plan: "yes",
        source: "no",
        category: "upstream",
        reason:
          "The DAT requires this value from the organizational cover. The XSD makes the element optional.",
      },
    },
  },
};
