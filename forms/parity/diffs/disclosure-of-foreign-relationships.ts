import type { FormDiff } from "../harness/model.ts";

export const DIFF: FormDiff = {
  slug: "disclosure-of-foreign-relationships",
  xml: "xml-mapping",
  wording: {
    labels: {
      category: "intentional",
      reason:
        "Use short labels for navigation and retain the complete disclosure questions and instructions as field help.",
    },
  },
  dat: {
    differingHelp: {
      "3-1": {
        plan: "The application cover supplies the EIN, or the UEI if an EIN is unavailable.",
        source:
          "Pre-populated from the Application cover sheet. This field is required.",
        category: "intentional",
        reason:
          "The DAT label specifies the UEI fallback. State it in the help alongside the source of the displayed answer.",
      },
    },
  },
};
