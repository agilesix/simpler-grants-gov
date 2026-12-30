import { ARRAY, fromScope, render, type Fields, type Json } from "../model.ts";

export interface UiControl {
  path: string;
  node: Json;
  help?: string;
  scalarList: boolean;
}

/**
 * The controls a JSON Forms UI schema lays out, in the order a reader
 * meets them. A control with `options.detail` lays out an array's items, whose scopes are
 * relative to the item. Help text is the control's own `options.description` when it has one,
 * else the controlled property's `description` in `schema`, as the renderer shows it.
 * Keep each occurrence. Controls for the same answer can have different instructions.
 */
export function uiControls(ui: Json, schema: Fields): UiControl[] {
  const controls: UiControl[] = [];
  const walk = (node: Json, prefix: string[]) => {
    if (node.type === "Control" && typeof node.scope === "string") {
      const segments = [...prefix, ...fromScope(node.scope)];
      const detail = node.options?.detail as Json | undefined;
      if (detail) return walk(detail, [...segments, ARRAY]);
      const direct = render(segments);
      const repeated = render([...segments, ARRAY]);
      // One scalar-list control represents the schema's repeated leaf, not one scalar.
      const scalarList = schema.has(repeated) && !schema.has(direct);
      const key = scalarList ? repeated : direct;
      controls.push({
        node,
        path: key,
        scalarList,
        help:
          (node.options?.description as string | undefined) ??
          schema.get(key)?.help,
      });
      return;
    }
    for (const child of (node.elements ?? []) as Json[]) walk(child, prefix);
  };
  walk(ui, []);
  return controls;
}

/** Parity compares one value per answer path, in document order. */
export function uiSchemaFields(ui: Json, schema: Fields): Fields {
  const fields: Fields = new Map();
  for (const { path, node, help } of uiControls(ui, schema)) {
    fields.set(path, {
      order: fields.size,
      label: node.label,
      help,
      rules: {},
    });
  }
  return fields;
}
