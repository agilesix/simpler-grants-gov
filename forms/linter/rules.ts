import rules from "./rules.json" with { type: "json" };

export { rules };
export type Rule = keyof typeof rules;
export function isRule(key: unknown): key is Rule {
  return typeof key === "string" && Object.hasOwn(rules, key);
}
export function ruleUrl(id: Rule) {
  return "/rules/" + id + "/";
}
export const ruleIds = Object.keys(rules) as Rule[];
export const guidelines: Record<number, string> = {
  1: "Use the same heading in the sidebar and on the page",
  2: "Use the numbers applicants see in the instructions",
  3: "Give every field a visible label",
  4: "Explain when an answer is required",
  5: "Show a follow-up question only when it applies",
  6: "Make it easy to compare the options",
  7: "Identify the person or site the applicant is editing",
  8: "Preserve the wording of certifications and burden statements",
};
export interface RuleInfo {
  title: string;
  guideline: number;
  level: "warning" | "suggestion" | "manual";
  why: string;
  action: string;
  limit: string;
  example: {
    label: string;
    note: string;
    message: string;
    before: string;
    after: string;
    format?: string;
    form?: string;
    field?: string;
    path?: string;
    check?: string;
    help?: string;
  };
}
export function getRule(id: Rule): RuleInfo {
  const { level, ...rest } = rules[id];
  if (level !== "manual" && level !== "warning" && level !== "suggestion")
    throw Error("Unknown level for " + id);
  return { ...rest, level };
}
