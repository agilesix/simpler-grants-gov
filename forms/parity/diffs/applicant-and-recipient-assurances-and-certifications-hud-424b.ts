import type { FormDiff, Pinned } from "../harness/model.ts";

const atSubmission = {
  plan: "yes",
  source: "no",
  category: "intentional",
  reason:
    "SGG supplies this value on submission. It can be absent while the applicant edits the form.",
} satisfies Pinned;

export const DIFF: FormDiff = {
  slug: "applicant-and-recipient-assurances-and-certifications-hud-424b",
  xml: "xml-mapping",
  wording: {
    help: {
      category: "intentional",
      reason:
        "The authorized representative section explains that the SF-424 supplies these details. Individual field help comes from the shared name and title questions.",
    },
  },
  jsonSchema: {
    differingRules: {
      "submission.signature/required": atSubmission,
      "submission.date_signed/required": atSubmission,
    },
  },
};
