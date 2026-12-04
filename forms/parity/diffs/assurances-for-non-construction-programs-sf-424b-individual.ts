import type { FormDiff } from "../harness/model.ts";

export const DIFF: FormDiff = {
  slug: "assurances-for-non-construction-programs-sf-424b-individual",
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
    },
  },
  xsd: {
    differingRules: {
      "AuthorizedRepresentative/RepresentativeTitle/required": {
        plan: "yes",
        source: "no",
        category: "upstream",
        reason:
          "The DAT requires this answer for the individual package. The XSD makes the element optional.",
      },
      "ApplicantOrganizationName/required": {
        plan: "yes",
        source: "no",
        category: "upstream",
        reason:
          "The DAT requires this answer for the individual package. The XSD makes the element optional.",
      },
    },
  },
};
