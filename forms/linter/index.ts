// The policy code accepts observations. It never reads a file, runs TypeSpec or edits an answer.
import {
  isRule,
  ruleIds,
  ruleLevel,
  rules,
  ruleUrl,
  type Rule,
} from "./rules.ts";

export type Claim = (typeof rules.HELP001.claims)[number];
export interface Field {
  form: string;
  path: string;
  help: string;
  required: boolean;
  blockIds?: string[];
}
export interface Setting {
  rule: Rule;
  form: string;
  owner: string;
  reason: string;
}
export interface Finding {
  rule: Rule;
  form: string;
  path: string;
  status: "warning" | "suggestion" | "unknown" | "disabled" | "match";
  message: string;
  url: string;
  expected?: string[];
  actual?: string[];
  setting?: Setting;
  location?: string;
}
export type Config = (form: string, rule: Rule) => Setting | undefined;
// Only violations take the configured severity. A match or an inconclusive
// observation keeps its own status.
export function activeLevel(form: string, rule: Rule, config?: Config) {
  const level = ruleLevel(rule);
  if (level !== "manual" && !config?.(form, rule)) return level;
}

export function settings(input: unknown, forms: readonly string[]): Config {
  if (!Array.isArray(input)) throw Error("Expected a list of disabled rules.");
  const seen = new Map<string, Setting>();
  for (const row of input) {
    if (
      !row ||
      Object.keys(row).sort().join() !== "form,owner,reason,rule" ||
      !isRule(row.rule) ||
      ruleLevel(row.rule) === "manual" ||
      !forms.includes(row.form) ||
      [row.owner, row.reason].some((v) => typeof v !== "string" || !v.trim())
    )
      throw Error(
        "Each disabled rule needs a known form and automated rule, an owner and a reason.",
      );
    const key = row.form + " / " + row.rule;
    if (seen.has(key)) throw Error("Duplicate setting for " + key);
    seen.set(key, Object.freeze({ ...row }));
  }
  return (form, rule) => seen.get(form + " / " + rule);
}
const normalize = (s: string) => s.trim().replace(/\s+/g, " ").toLowerCase();
const words = (s: string) =>
  " " +
  normalize(s)
    .replace(/[^\p{L}\p{N}]+/gu, " ")
    .trim() +
  " ";
type Outcome = Pick<Finding, "message" | "actual" | "expected"> & {
  status?: "match" | "unknown";
};
type Detector = (
  field: Field,
  text: string,
  observe: (c: Claim) => string[] | undefined,
) => Outcome | undefined;
const detectors: Record<"HELP001" | "HELP002", Detector> = {
  HELP001({ form, blockIds }, text, observe) {
    const matching = rules.HELP001.claims.filter(
      (c) =>
        (!c.form || c.form === form) &&
        (!c.block || blockIds?.includes(c.block)) &&
        text.endsWith(normalize(c.suffix)),
    );
    const claim = matching.length === 1 ? matching[0] : undefined;
    // A familiar ending cannot explain an earlier condition in the same help.
    const prefix = words(
      claim ? text.slice(0, -normalize(claim.suffix).length) : text,
    );
    const otherCondition = rules.HELP001.reviewPhrases.some((phrase) =>
      prefix.includes(words(phrase)),
    );
    if (!matching.length && !otherCondition) return;
    const actual = claim && !otherCondition ? observe(claim) : undefined;
    if (!claim || !actual)
      return {
        status: "unknown",
        message:
          "Review this condition manually. The wording or samples are outside the supported cases.",
      };
    const expected = claim.values;
    const missing = expected.filter((x) => !actual.includes(x));
    const extra = actual.filter((x) => !expected.includes(x));
    const notes = [];
    if (missing.length)
      notes.push(
        "Omitting this answer still passed for " + missing.join(", ") + ".",
      );
    if (extra.length)
      notes.push(
        "Omitting this answer failed for " +
          extra.join(", ") +
          ", outside the choices in the matched condition.",
      );
    return {
      status: notes.length ? undefined : "match",
      message: notes.join(" ") || "The sample checks agree with the help.",
      expected,
      actual,
    };
  },
  HELP002(field, text) {
    const padded = " " + text + " ";
    if (
      !rules.HELP002.sentences.some((sentence) =>
        padded.includes(" " + normalize(sentence) + " "),
      )
    )
      return;
    if (field.required)
      return {
        message:
          "Check whether the required marker already conveys this sentence.",
      };
    return {
      status: "unknown",
      message:
        "The text says this field is required. Check whether the requirement depends on another answer.",
    };
  },
};
export function check(
  field: Field,
  observe: (c: Claim) => string[] | undefined,
  config?: Config,
): Finding[] {
  const { form, path } = field,
    text = normalize(field.help);
  const result: Finding[] = [];
  for (const rule of Object.keys(detectors) as (keyof typeof detectors)[]) {
    const level = activeLevel(form, rule, config);
    if (!level) continue;
    const outcome = detectors[rule](field, text, observe);
    if (!outcome) continue;
    const { status = level, ...details } = outcome;
    result.push({ form, path, rule, url: ruleUrl(rule), status, ...details });
  }
  return result;
}
export function disabledRules(form: string, config?: Config): Finding[] {
  const rows: Finding[] = [];
  for (const rule of ruleIds) {
    const setting = config?.(form, rule);
    if (setting)
      rows.push({
        form,
        path: "*",
        rule,
        url: ruleUrl(rule),
        setting,
        status: "disabled",
        message: setting.reason,
      });
  }
  return rows;
}
