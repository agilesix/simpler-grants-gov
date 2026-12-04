import type { FormDiff } from "../harness/model.ts";

export const DIFF: FormDiff = {
  slug: "budget-information-for-construction-programs-sf-424c",
  xml: "xml-mapping",
  wording: {
    labels: {
      category: "intentional",
      reason:
        "The DAT labels most amount cells with a dollar sign. Use the source cost category as the section heading and the column meaning as the field label.",
    },
    help: {
      category: "intentional",
      reason:
        "The section headings identify each cost category. Shared column help describes what to enter or how the amount is calculated.",
    },
  },
  dat: {
    differingRules: {
      "17-2/maxLength": {
        plan: null,
        source: 100,
        category: "upstream",
        reason:
          "100 is the maximum percentage. The input limits the integer value to 0 through 100.",
      },
    },
  },
};
