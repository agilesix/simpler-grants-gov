import type { UiControl } from "../parity/harness/flatten/uiSchema.ts";
import type { FlatField, Json } from "../parity/harness/model.ts";
import { rules } from "./rules.ts";

type ControlFinding = {
  rule: "NUM001" | "LABEL001" | "LABEL002" | "CHOICE001" | "CHOICE002";
  path: string;
  message: string;
};

// JSON Forms uses the control's label, then the schema title, then a name
// derived from the scope. An omitted label alone does not mean an empty UI.
function visibleLabel(node: Json, title?: string) {
  const label = node.label;
  const text =
    label === false || label?.show === false
      ? ""
      : typeof label === "string"
        ? label
        : (label?.text ?? title);
  // buildSggWidgetProps keeps the schema title when a legacy widget receives
  // an empty label. Native controls receive the empty label directly.
  const widget = node.options?.widget;
  if (
    text === "" &&
    (widget?.startsWith("Legacy") ||
      ["Radio", "MultiSelect", "Attachment", "AttachmentArray"].includes(
        widget,
      ))
  )
    return title;
  return text?.trim();
}

export function controlFindings(
  { node, path, scalarList }: UiControl,
  field: FlatField,
): ControlFinding[] {
  const issues: ControlFinding[] = [];
  const label = visibleLabel(node, field.label);
  if (label === "")
    issues.push({
      rule: "LABEL001",
      path,
      message: "Give the control a visible label.",
    });
  else if (label && /^(?:\d+(?:\.?[a-z])?[.):]?|\(\d+[a-z]?\))$/i.test(label))
    issues.push({
      rule: "LABEL002",
      path,
      message: `“${label}” identifies an item but does not say what to enter.`,
    });
  else if (label && /^(\d+(?:\.?[a-z])?)[.):]\s+\1[.):](?:\s|$)/i.test(label))
    issues.push({
      rule: "NUM001",
      path,
      message: `The item number appears twice at the start of “${label}”.`,
    });

  // The parity harness represents both yes/no booleans and scalar lists
  // with an enum. Their default controls are a checkbox and a multiselect.
  const choices = field.rules.enum;
  if (
    !Array.isArray(choices) ||
    scalarList ||
    field.isBoolean ||
    node.options?.readonly
  )
    return issues;
  const widget = node.options?.widget?.replace(/^Legacy/, "");

  const { CHOICE001: short, CHOICE002: medium } = rules;
  const n = choices.length;
  if (
    (!widget || widget === "Select") &&
    n >= short.minChoices &&
    n <= short.maxChoices &&
    choices.every((c) => c.length <= short.maxLabelLength)
  ) {
    issues.push({
      rule: "CHOICE001",
      path,
      message: `This dropdown has ${n} short choices. Try radio buttons so applicants can compare them.`,
    });
  }
  if (widget === "Radio" && n >= medium.minChoices && n <= medium.maxChoices) {
    issues.push({
      rule: "CHOICE002",
      path,
      message: `This question has ${n} radio buttons. Compare the layout with a dropdown.`,
    });
  }
  return issues;
}
