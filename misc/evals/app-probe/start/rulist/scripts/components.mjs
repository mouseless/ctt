// Writes sheets/schema/components.schema.json from the components' props in
// app/components, as Bake.vue reads them. `npm run pages` runs it first.
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { basename, join } from "node:path";
import ts from "typescript";
import { parse } from "vue/compiler-sfc";

const plainTypes = ["string", "number", "boolean"];
const ref = name => ({ $ref: `#/$defs/${name}` });
const list = items => ({ type: "array", items });

function readFiles(folder, extension) {
  return readdirSync(folder, { recursive: true })
    .filter(name => name.endsWith(extension))
    .sort()
    .map(name => ({ name: basename(name, extension), text: readFileSync(join(folder, name), "utf8") }));
}

/** Every node in a script. */
function* walk(node) {
  yield node;
  for(const child of node.getChildren()) { yield* walk(child); }
}

function readNodes({ name, text }) {
  return [...walk(ts.createSourceFile(`${name}.ts`, text, ts.ScriptTarget.Latest, true))];
}

const components = readFiles("app/components", ".vue")
  .filter(({ name }) => name !== "Bake")
  .map(({ name, text }) => ({ name, nodes: readNodes({ name, text: parse(text).descriptor.scriptSetup?.content ?? "" }) }));
const interfaces = new Map([...readFiles("app/utils", ".ts").map(readNodes), ...components.map(({ nodes }) => nodes)]
  .flat()
  .filter(ts.isInterfaceDeclaration)
  .map(node => [node.name.text, node]));
const used = new Set();

/** A prop's type. Bake.vue puts what a value reads in any plain one's place. */
function readType(type) {
  if(ts.isFunctionTypeNode(type)) { return { anyOf: [ref("Action"), list(ref("Action"))] }; }
  if(ts.isArrayTypeNode(type)) { return list(readNamed(type.elementType)); }

  const types = (ts.isUnionTypeNode(type) ? [...type.types] : [type])
    .filter(({ kind }) => kind !== ts.SyntaxKind.UndefinedKeyword);
  if(types.every(item => ts.isLiteralTypeNode(item) && ts.isStringLiteral(item.literal))) {
    return { enum: types.map(item => item.literal.text) };
  }

  const names = types.map(item => item.getText());
  if(names.every(name => plainTypes.includes(name))) {
    return { anyOf: [...names.map(name => ({ type: name })), ref("Value")] };
  }

  return types.length === 1 ? readNamed(types[0]) : {};
}

function readNamed(type) {
  const name = type.getText();
  if(name === "Spec") { return ref("Component"); }
  if(plainTypes.includes(name)) { return { type: name }; }
  if(!interfaces.has(name)) { return {}; }
  used.add(name);

  return ref(name);
}

function readProps(members) {
  const props = members.filter(ts.isPropertySignature);
  const required = props
    .filter(({ type, questionToken }) => !questionToken && !ts.isArrayTypeNode(type) && !ts.isFunctionTypeNode(type))
    .map(({ name }) => name.text);

  return {
    ...(required.length && { required }),
    properties: Object.fromEntries(props.map(({ name, type }) => [name.text, readType(type)]))
  };
}

function readComponent({ nodes }) {
  const call = name => nodes.find(node => ts.isCallExpression(node) && node.expression.getText() === name);
  const type = call("defineProps")?.typeArguments[0];
  const props = [...type?.members ?? interfaces.get(type?.getText())?.members ?? []];
  const loads = props.some(({ name }) => name.text === "data");
  const { properties, ...rest } = readProps(props.filter(({ name }) => !["data", "loading"].includes(name.text)));

  return {
    ...rest,
    properties: {
      ...properties,
      ...(loads && { data: ref("Source") }),
      ...(call("defineModel") && { model: { type: "string" } })
    }
  };
}

const types = Object.fromEntries(components.map(component => [component.name, readComponent(component)]));
// one may use another, so the set grows as it's read
for(const name of used) { types[name] = readProps([...interfaces.get(name).members]); }

// a schema file names only what it holds, so it names one of each, that sheets/bake.ctts describes
const outside = {
  Value: { oneOf: [ref("Data")] },
  Action: { oneOf: [ref("Request")] },
  Source: { oneOf: [ref("Remote")] },
  Data: {},
  Request: {},
  Remote: {}
};
const schema = { $defs: { Component: { oneOf: components.map(({ name }) => ref(name)) }, ...types, ...outside } };
writeFileSync("sheets/schema/components.schema.json", `${JSON.stringify(schema, undefined, 2)}\n`);
