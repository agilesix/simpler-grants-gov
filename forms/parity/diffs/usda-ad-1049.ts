import type { FormDiff } from "../harness/model.ts";
import { forwardPopulated, sharedDat } from "./drug-free-workplace.ts";

const shared = sharedDat();

export const DIFF: FormDiff = {
  slug: "usda-ad-1049",
  dat: {
    differingLabels: shared.differingLabels,
    differingHelp: {
      ...shared.differingHelp,
      "05-1": forwardPopulated(
        "Enter the legal name of the organization.",
        true,
      ),
    },
  },
};
