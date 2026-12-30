import { rules, ruleUrl, type Rule } from "../../../../../linter/rules.ts";

export default function RuleLinks({ ids }: { ids?: Rule[] }) {
  return ids?.map((id) => (
    <p key={id}>
      <a className="usa-link" href={ruleUrl(id)}>
        {id} · {rules[id].title}
      </a>{" "}
      (proposed)
    </p>
  ));
}
