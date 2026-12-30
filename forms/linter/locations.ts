// Only use TypeSpec for navigation. The emitted validation result is authoritative for these examples.
import { join, relative } from "node:path";
import {
  compile,
  getSourceLocation,
  isArrayModelType,
  NodeHost,
  type ModelProperty,
} from "@typespec/compiler";
import { jsonPropertyName, modelProperties, resolveForms } from "simpler-forms";

import { FORMS_ROOT } from "../parity/harness/load.ts";
import { ARRAY } from "../parity/harness/model.ts";
import type { Finding } from "./index.ts";

export async function locate(rows: Finding[]) {
  const program = await compile(NodeHost, join(FORMS_ROOT, "specs/main.tsp"), {
    noEmit: true,
  });
  if (program.hasError())
    throw Error(
      "TypeSpec could not compile. Run npm run compile in forms/ first.",
    );
  const forms = new Map(
    resolveForms(program).forms.map((f) => [f.id, f.model]),
  );
  for (const row of rows) {
    let model = forms.get(row.form);
    const parts = row.path.split(".");
    for (const [i, part] of parts.entries()) {
      if (!model) break;
      const repeated = part.endsWith(ARRAY);
      const name = repeated ? part.slice(0, -ARRAY.length) : part;
      const matches: ModelProperty[] = modelProperties(model).filter(
        (p) => jsonPropertyName(program, p, "snake") === name,
      );
      if (matches.length !== 1) break;
      const prop = matches[0];
      let { type } = prop;
      if (type.kind === "Model" && isArrayModelType(type)) {
        if (!repeated) break;
        type = type.indexer.value;
      } else if (repeated) break;
      if (i === parts.length - 1) {
        const { file, pos } = getSourceLocation(prop);
        row.location =
          relative(FORMS_ROOT, file.path) +
          ":" +
          (1 + file.getLineAndCharacterOfPosition(pos).line);
      }
      if (type.kind !== "Model") break;
      model = type;
    }
  }
}
