import type { FormDiff, Pinned } from "../harness/model.ts";
import { SHARED_HELP } from "./common.ts";

const LEGACY_AUDIT_QUESTION =
  "Has your organization been audited within the last 5 fiscal years? (If the answer is “Yes” and this report was issued under the Single Audit Act please note this in the box below marked “Additional Information” and if not issued under the “Single Audit Act”, please provide a link to the audit report in the Hyperlink space below, or attach a copy to your application’s ATTACHMENTS FORM).";

const COVER_HELP: Pinned = {
  plan: "Pre-populated from the SF-424 or SF-424 Mandatory for this application.",
  source: "Pre-populated from the SF-424.",
  category: "intentional",
  reason:
    "The DAT's input source column lists both supported application covers.",
};

const NAME_HELP: Pinned = {
  ...COVER_HELP,
  plan: "From the application cover.",
};

const SIGN_ON_SUBMIT: Pinned = {
  plan: "yes",
  source: "no",
  category: "intentional",
  reason:
    "The form requires this value after submission. A saved draft can omit it.",
};

const EMAIL_LENGTH: Pinned = {
  plan: 1,
  source: null,
  category: "intentional",
  reason:
    "The shared email question uses the email format, which rejects an empty value.",
};

export const DIFF: FormDiff = {
  slug: "grant-program-accounting-system-financial-capability-questionnaire-fns-906",
  xml: "xml-mapping",
  dat: {
    differingLabels: {
      "4-1-1": {
        plan: "Has your organization been audited within the last five fiscal years?",
        source: `1. ${LEGACY_AUDIT_QUESTION}`,
        category: "intentional",
        reason:
          "The form puts instructions for choosing an audit evidence route in the help below the question.",
      },
      "7-3-2": {
        plan: "First Name",
        source: "First",
        category: "intentional",
        reason: "Use the full label from the shared name question.",
      },
      "7-3-3": {
        plan: "Middle Name",
        source: "Middle",
        category: "intentional",
        reason: "Use the full label from the shared name question.",
      },
      "7-3-4": {
        plan: "Last Name",
        source: "Last",
        category: "intentional",
        reason: "Use the full label from the shared name question.",
      },
    },
    differingHelp: {
      "2-2": COVER_HELP,
      "2-3": COVER_HELP,
      "4-1-1": {
        plan: "If yes, answer all three audit findings. For a report issued under the Single Audit Act, say so in Additional information. Otherwise, enter a link to the audit report or upload a copy on the separate Attachments form.",
        source: `${LEGACY_AUDIT_QUESTION} This field is required.`,
        category: "intentional",
        reason:
          "Give the applicant the same three evidence routes in separate, direct instructions.",
      },
      "3-1-1": {
        ...SHARED_HELP,
        plan: "Select Yes or No.",
        source:
          "Has your organization received a Federal award within the past 3 years? This field is required.",
      },
      "3-2-1": {
        ...SHARED_HELP,
        plan: "Select Yes or No.",
        source:
          "Does your organization utilize accounting software to manage your financial records? This field is required.",
      },
      "3-3-1": {
        ...SHARED_HELP,
        plan: "Select Yes or No.",
        source:
          "Does your accounting system identify the receipt and expenditure of program funds separately for each grant? This field is required.",
      },
      "3-4-1": {
        ...SHARED_HELP,
        plan: "Select Yes or No.",
        source:
          "Does your organization have a dedicated individual responsible for monitoring organizational funds, such as an accountant or a finance manager? This field is required.",
      },
      "3-5-1": {
        ...SHARED_HELP,
        plan: "Select Yes or No.",
        source:
          "Does your organization separate the duties for staff handling the approval of transactions and the recording and payment of funds? This field is required.",
      },
      "3-6-1": {
        ...SHARED_HELP,
        plan: "Select Yes or No.",
        source:
          "Does your organization have the ability to specifically identify and allocate employee effort to an applicable program? This field is required.",
      },
      "3-7-1": {
        ...SHARED_HELP,
        plan: "Select Yes or No.",
        source:
          "Does your organization have a property/inventory management system in place to track location and value of equipment purchased under the award? This field is required.",
      },
      "4-2-1": {
        plan: "Required if the applicant reports an audit in the last five fiscal years.",
        category: "intentional",
        reason:
          "Keep the conditional requirement beside the question without repeating the label.",
        source:
          "If your organization has been audited within the last 5 fiscal years, was there a “Qualified Opinion” or an “Adverse Opinion”? This field is required when Audited is Yes.",
      },
      "4-3-1": {
        plan: "Required if the applicant reports an audit in the last five fiscal years.",
        category: "intentional",
        reason:
          "Keep the conditional requirement beside the question without repeating the label.",
        source:
          "If your organization has been audited within the last 5 fiscal years, was there a “Material Weakness” disclosed? This field is required when Audited is Yes.",
      },
      "4-4-1": {
        plan: "Required if the applicant reports an audit in the last five fiscal years.",
        category: "intentional",
        reason:
          "Keep the conditional requirement beside the question without repeating the label.",
        source:
          "If your organization has been audited within the last 5 fiscal years, was there a “Significant Deficiency” disclosed? This field is required when Audited is Yes.",
      },
      "5-0": {
        plan: null,
        category: "intentional",
        reason: "The form shows this instruction once in the question label.",
        source: "Provide Hyperlink (if available).",
      },
      "6-0": {
        plan: null,
        category: "intentional",
        reason: "The form shows this instruction once in the question label.",
        source:
          "Additional information including expanding on responses in previous sections.",
      },
      "7-3-1": NAME_HELP,
      "7-3-2": NAME_HELP,
      "7-3-3": NAME_HELP,
      "7-3-4": NAME_HELP,
      "7-3-5": NAME_HELP,
      "7-4": COVER_HELP,
      "7-5": COVER_HELP,
    },
  },
  jsonSchema: {
    differingRules: {
      "signature/required": SIGN_ON_SUBMIT,
      "signature_date/required": SIGN_ON_SUBMIT,
      "email/minLength": EMAIL_LENGTH,
    },
  },
  jsonSchemaVsXsd: {
    differingRules: {
      "email/minLength": { ...EMAIL_LENGTH, plan: null, source: 1 },
    },
  },
};
