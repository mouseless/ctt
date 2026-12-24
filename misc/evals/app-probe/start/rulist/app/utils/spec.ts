/** A node of a page's JSON. Its `$type` names a component, a value or an action. */
export interface Spec {
  $type: string;
  [prop: string]: unknown;
}

/** What a spec's values read, each by the `$type` of the same name. */
export interface Scope {
  /** The address's parameters and query. */
  route: Record<string, unknown>;
  /** What the page's inputs hold, by their `model`. */
  state: Record<string, unknown>;
  /** The nearest loaded data, or the row. */
  data?: unknown;
  /** What a component runs its action with. */
  payload?: unknown;
  /** What the action's last request answered. */
  response?: unknown;
}

const readers: Record<string, (scope: Scope) => unknown> = {
  Route: scope => scope.route,
  State: scope => scope.state,
  Data: scope => scope.data,
  Payload: scope => scope.payload,
  Response: scope => scope.response
};

/** Puts what they read in place of a spec's values, and leaves other nodes. */
export function resolve(value: unknown, scope: Scope): unknown {
  if(Array.isArray(value)) { return value.map(item => resolve(item, scope)); }
  if(typeof value !== "object" || value === null) { return value; }
  if(!("$type" in value)) {
    return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, resolve(item, scope)]));
  }

  const spec = value as Spec;
  if(spec.$type === "Path") { return resolvePath(spec, scope); }

  const reader = readers[spec.$type];

  return reader ? readProp(reader(scope), spec.prop as string | undefined) : spec;
}

/** Fills the `{id}`s of a spec's path from its `params`, else the address's. */
export function resolvePath(spec: Spec, scope: Scope) {
  const params = { ...scope.route, ...resolve(spec.params ?? {}, scope) as object } as Record<string, unknown>;

  return (spec.path as string).replace(/\{(\w+)\}/g, (_, name) => encodeURIComponent(String(params[name])));
}

function readProp(value: unknown, prop?: string) {
  const names = prop?.split(".") ?? [];

  return names.reduce((item, name) => (item as Record<string, unknown> | undefined)?.[name], value);
}
