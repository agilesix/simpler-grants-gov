import type { FormDiff } from "../harness/model.ts";

export const DIFF: FormDiff = {
  slug: "afri-project-type",
  xml: "xml-mapping",
  xsd: {
    differingRules: {
      "GrantType_Group/OtherDescription/minLength": {
        plan: 1,
        source: 0,
        category: "upstream",
        reason:
          "The DAT requires an explanation for Other. The XSD allows an empty string.",
      },
    },
  },
};
