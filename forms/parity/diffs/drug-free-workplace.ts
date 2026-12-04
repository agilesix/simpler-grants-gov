import type { FormDiff, Pinned, Recorded } from "../harness/model.ts";
import { FORWARD_POPULATED } from "./attestation.ts";
import { SHARED_HELP, standardLabel } from "./common.ts";

// Differences USDA's two drug-free workplace forms, AD-1049 and AD-1052, share.

const COVER_SHEET = "Pre-populated from the Application cover sheet.";
const REQUIRED = " This field is required.";

/** Help for an answer Grants.gov copies from the SF-424, pinned word for word. */
export const forwardPopulated = (plan: string, required: boolean): Pinned => ({
  ...FORWARD_POPULATED,
  plan,
  source: required ? COVER_SHEET + REQUIRED : COVER_SHEET,
});

const submitted: Pinned = {
  ...SHARED_HELP,
  plan: "Completed by Grants.gov upon submission.",
  source: "Completed by Grants.gov upon submission." + REQUIRED,
};

const CHECKBOX_LABEL: Recorded = {
  category: "intentional",
  reason:
    "The DAT splits the checkbox's label into the word Check and the sentence after the box (04-2). The form joins them into one label.",
};

/** Labels, help, and constraints that differ from the DAT on both forms. */
export const sharedDat = (): Required<
  Pick<NonNullable<FormDiff["dat"]>, "differingLabels" | "differingHelp">
> => ({
  differingLabels: {
    "03-02": standardLabel("Street 1", "Street1"),
    "03-03": standardLabel("Street 2", "Street2"),
    "03-05": standardLabel("County/Parish", "County"),
    "04-1": {
      ...CHECKBOX_LABEL,
      plan: "Check if there are workplaces on file that are not identified here.",
      source: "Check",
    },
  },
  differingHelp: {
    "03-05": {
      ...SHARED_HELP,
      plan: "Enter the county or parish.",
      source: "Enter the County.",
    },
    "03-07": {
      ...SHARED_HELP,
      plan: "Select the state. This field is required if the country is the United States.",
      source:
        "Select the state, US possession or military code from the provided list.",
    },
    "03-09": {
      ...SHARED_HELP,
      plan: "Enter the zip / postal code. This field is required if the country is the United States.",
      source:
        "Enter the Postal Code (e.g., ZIP code). This field is required if the Country is United States.",
    },
    "06-2": forwardPopulated("Enter the prefix.", false),
    "06-3": forwardPopulated("Enter the first name.", false),
    "06-4": forwardPopulated("Enter the middle name.", false),
    "06-5": forwardPopulated("Enter the last name.", true),
    "06-6": forwardPopulated("Enter the suffix.", false),
    "06-7": forwardPopulated("Enter the position title.", true),
    "07-1": submitted,
    "07-2": submitted,
  },
});
