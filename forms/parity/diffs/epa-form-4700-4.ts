import type { FormDiff, Pinned } from "../harness/model.ts";

const yesNoHelp = {
  plan: "Select Yes or No.",
  source: null,
  category: "intentional",
  reason: "Reuse the library's help for the optional Yes/No answer.",
} satisfies Pinned;

const enteredText = {
  plan: 1,
  source: 0,
  category: "intentional",
  reason:
    "SGG rejects an explicitly empty string. An unanswered optional field stays absent.",
} satisfies Pinned;

const email = {
  plan: null,
  source: 1,
  category: "intentional",
  reason:
    "The shared SGG email format rejects an empty address and preserves the 60-character cap.",
} satisfies Pinned;

export const DIFF: FormDiff = {
  slug: "epa-form-4700-4",
  xml: "xml-mapping",
  dat: {
    differingHelp: {
      "01-B-0": {
        plan: "SGG fills this from the application.",
        source: "Pre-populated from the Application cover sheet.",
        category: "intentional",
        reason:
          "Existing SGG fills the UEI from the application record. Preserve this source for the migration.",
      },
      "02-1": yesNoHelp,
      "06-1": yesNoHelp,
      "06-2": yesNoHelp,
      "07-1-1": yesNoHelp,
      "07-2-1": yesNoHelp,
      "07-3-1": yesNoHelp,
      "07-4-1": yesNoHelp,
      "08-A-1": yesNoHelp,
      "09-A-1": yesNoHelp,
      "12-1-b": {
        plan: "Enter the title of the official who will certify this form.",
        source:
          "Pre-populated from the Application cover sheet. This is a required field.",
        category: "intentional",
        reason:
          "The existing SGG form requires the applicant to enter the certifying official's title.",
      },
    },
  },
  xsd: {
    differingRules: {
      "ApplicantInfo/ApplicantAddress/Address/minLength": enteredText,
      "Email/minLength": email,
      "CivilRightsLawSuits1/minLength": enteredText,
      "CivilRightsLawSuits2/minLength": enteredText,
      "CivilRightsLawSuits3/minLength": enteredText,
      "Construction2/minLength": enteredText,
      "Policy2/minLength": enteredText,
      "Program/minLength": enteredText,
    },
  },
  jsonSchemaVsXsd: {
    differingRules: {
      "point_of_contact_email/minLength": email,
    },
  },
};
