// Counts a run's scores into its .record/scores.json: a row for each closed item,
// with each camp's figures and the rulist's rules.
//
//   node score.mjs .work/<run>
import { existsSync, readFileSync, readdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { readJson, turnsByItem } from "./transcripts.mjs";

/** About how many tokens a camp wrote its own tests in: scripts it threw away, but the Python that edits its app. */
function testTokens(lines) {
  return lines
    .flatMap(({ type, message }) => type === "assistant" ? message.content : [])
    .filter(part => part.type === "tool_use" && /\/(?:probe[^/]*|\.tmp\/.*(?<!\.py))$/.test(part.input.file_path ?? ""))
    .reduce((all, part) => all + Math.round(JSON.stringify(part.input).length / 3.5), 0);
}

/** What a camp needed for an item, in all its turns. */
function figures(turns) {
  // a request shows once for each part of its answer
  const requests = new Map();
  for(const { type, message } of turns.flat()) {
    if(type === "assistant") { requests.set(message.id, Math.max(requests.get(message.id) ?? 0, message.usage.output_tokens)); }
  }
  const spans = turns.map(turn => {
    const times = turn.filter(line => line.timestamp && ["user", "assistant"].includes(line.type)).map(line => Date.parse(line.timestamp));

    return (Math.max(...times) - Math.min(...times)) / 1000;
  });

  return {
    tokens: [...requests.values()].reduce((all, each) => all + each, 0),
    tests: testTokens(turns.flat()),
    seconds: Math.round(spans.reduce((all, each) => all + each, 0))
  };
}

/** What the product owner sent back to a camp for an item. */
function sentBack(run, item, camp) {
  const folder = join(run, "product/reviews");
  const verdicts = readdirSync(folder).filter(name => name.startsWith(`${item}-${camp}-`)).sort().map(name => readJson(folder, name));
  const defects = verdicts.flatMap(verdict => verdict.defects);

  return {
    defects: defects.length,
    broke: defects.filter(defect => defect.earlier).length,
    open: verdicts.at(-1).accepted ? 0 : verdicts.at(-1).defects.length
  };
}

/** A sheet's rules, each with its own selector and those around it. */
function rules(text) {
  const plain = text.replace(/\/\*[\s\S]*?\*\/|"(?:\\.|[^"\\])*"|`[^`]*`/g, part => part.startsWith("/*") ? "" : part[0] + part[0]);
  const found = [];
  const around = [];
  let head = "";
  for(const letter of plain) {
    if(letter === "{") {
      const outer = around.at(-1) ?? { builds: false, selector: "" };
      const selector = head.trim();
      const block = selector.startsWith("@");
      const builds = block ? outer.builds || /^@(source|target|map)\b(?!.*\b(schema|tree)\b)/.test(selector) : outer.builds;
      const rule = !block && builds && !outer.value && !/^[-\w]+:\s/.test(selector);
      around.push({ builds, value: outer.value || (builds && !block && !rule), selector: rule ? `${outer.selector} ${selector}`.trim() : outer.selector });
      if(rule) { found.push(around.at(-1).selector); }
    }
    if(letter === "}") { around.pop(); }
    head = "{};".includes(letter) ? "" : head + letter;
  }

  return found;
}

/** Whether a rule is one page's, names one path, operation or type, or anything outside the semantic marks. */
function isOverride(selector, sheet) {
  const one = /(?:#(?!\()|\[(?:id|name|operation-id|route)=)/;

  return sheet.startsWith("overrides/") || new RegExp(`\\b(?:path|operation|model|page)${one.source}`).test(selector) || (sheet !== "semantics.ctts" && one.test(selector));
}

function countRules(folder) {
  const found = readdirSync(folder, { recursive: true })
    .filter(name => name.endsWith(".ctts"))
    .flatMap(name => rules(readFileSync(join(folder, name), "utf8")).map(selector => isOverride(selector, name)));

  return { all: found.length, overrides: found.filter(Boolean).length };
}

const run = process.argv[2];
if(!existsSync(join(run ?? "", ".record/camps.json"))) {
  console.error("usage: node score.mjs .work/<run>");
  process.exit(2);
}

const camps = Object.entries(readJson(run, ".record/camps.json")).map(([letter, camp]) => ({ letter, camp, items: turnsByItem(run, letter) }));
const closed = readdirSync(join(run, ".record")).map(name => name.match(/^(\d\d)-sheets$/)?.[1]).filter(Boolean).sort();
const rows = closed.map(item => ({
  item: readFileSync(join(run, "product/items", `${item}.md`), "utf8").match(/^# (.*)/m)[1],
  ...Object.fromEntries(camps.map(({ letter, camp, items }) => [camp, { ...figures(items[Number(item) - 1]), ...sentBack(run, item, letter) }])),
  rules: countRules(join(run, ".record", `${item}-sheets`))
}));
writeFileSync(join(run, ".record/scores.json"), `${JSON.stringify(rows, null, 2)}\n`);
