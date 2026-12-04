import planData from "../../site/src/content/forms/supplementary-cover-sheet-for-neh-state-councils.json" with { type: "json" };
import { planFields, type Plan } from "../harness/flatten/plan.ts";
import type { FormDiff, Pinned } from "../harness/model.ts";

const plan = planFields(planData as Plan, "json_path");
const director =
  "117 110 111 112 113 114 2868 142 2869 123 124 126 1245 1246 4 1247 6 7 8 9 10 11 12 13 2833 2834 2835 2836 2837 2838 2839 2840 2841 2842 2843 2844 2845 2846 2847 2848 2849 140 74 75 76 2859 2860 77 79 80 81 82 83 84 85 86 87 88 89 90 129 125 101 102 103 104 105 106 2861 27 28 29 30 31 32 33 34 35 36 37 38 39 40 2851 99 2852 2853 127 2870 42 43 44 45 46 47 48 49 50 52 53 54 55 56 57 59 61 2854 2855 60 15 16 1248 1249 19 20 21 22 23 24 25 65 2850 69 70 71 2856 2857 2858 63 64 66 67 2882 141 108 2862 2863 2864 2865 119 130 144 145 146 2866 96 120 2832 2871 2872 2873 92 2874 2875 2876 2877 94 2878 97 132 72 2880 2881".split(
    " ",
  );
const council =
  "701603 701602 710527 700126 701601 700232 701689 701694 701702 700490 700521 701737 709481 701752 700392 701607 701769 700828 700961 701879 701330 701905 701648 701759 700614 701778 701780 700735 701799 701806 701808 701813 700812 701820 701821 701842 701844 700976 701605 700991 701851 701852 709321 701037 701857 701860 701130 701943 701965 701901 701395 703136 701974 701758 701914 701919".split(
    " ",
  );
const project = [
  "",
  ..."117 110 111 112 113 114 2868 142 2869 123 124 126 1245 1246 4 1247 6 7 8 9 10 11 12 13 2833 2834 2835 2836 2837 2838 2839 2840 2841 2842 2843 2844 2845 2846 2847 2848 2849 140 74 75 76 2859 2860 77 79 80 81 82 83 84 85 86 87 88 89 90 129 125 101 102 103 104 105 106 2861 27 28 29 30 31 32 33 34 35 36 37 38 39 40 2851 99 2852 2853 127 2870 42 43 44 45 46 47 48 49 50 52 53 54 55 56 57 59 61 2854 2855 60 15 16 1248 1249 19 20 21 22 23 24 25 65 2850 69 70 71 2856 2857 2858 63 64 66 67 2882 141 108 2862 2863 2864 2865 119 130 144 145 146 2866".split(
    " ",
  ),
];

function usesOfficialNames(path: string, source: string[]): Pinned {
  const labels = plan.get(path)?.rules.enum;
  if (!labels) throw new Error("Missing official choice labels for " + path);
  return {
    plan: labels,
    source,
    category: "intentional",
    reason:
      "Applicants select the official names. The XML mapping writes the corresponding original codes.",
  };
}

const projectFieldType = {
  plan: null,
  source: "ProjFieldCodeType",
  category: "intentional",
  reason:
    "The plan lists applicant-facing options. The XML maps them to the source code type.",
} satisfies Pinned;

export const DIFF: FormDiff = {
  slug: "supplementary-cover-sheet-for-neh-state-councils",
  xml: "xml-mapping",
  wording: {
    labels: {
      category: "intentional",
      reason:
        "Use the same applicant prompts, with shorter labels and the field descriptions supplying the conditions.",
    },
    help: {
      category: "intentional",
      reason:
        "Choose the official names in the preview. Numeric code handling belongs to the XML mapping rather than applicant help. Instructions explain when follow-up choices appear.",
    },
  },
  xsd: {
    differingRules: {
      "ApplicationInfoGroup/SupGrantNumber/minLength": {
        plan: 1,
        source: 0,
        category: "upstream",
        reason:
          "The DAT requires a grant number on Supplement applications. The wire type permits an empty value.",
      },
      "ApplicationInfoGroup/ProjFieldCode/enumType": projectFieldType,
      "ApplicationInfoGroup/ProjFieldCode2/enumType": projectFieldType,
      "ApplicationInfoGroup/ProjFieldCode3/enumType": projectFieldType,
    },
  },
  jsonSchemaVsXsd: {
    differingRules: {
      "project_director.major_field/enum": usesOfficialNames(
        "project_director.major_field",
        director,
      ),
      "institution.council/enum": usesOfficialNames(
        "institution.council",
        council,
      ),
      "application.fields.primary/enum": usesOfficialNames(
        "application.fields.primary",
        project,
      ),
      "application.fields.secondary/enum": usesOfficialNames(
        "application.fields.secondary",
        project,
      ),
      "application.fields.tertiary/enum": usesOfficialNames(
        "application.fields.tertiary",
        project,
      ),
    },
  },
};
