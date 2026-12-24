// Tells whether a run's agents looked where they shouldn't: the rest of this
// repository, the probe, or another agent's folder. It reads all they asked for
// and all they got from their transcripts, and gives a line for each find.
//
//   node trace.mjs .work/<run>
import { join, resolve } from "node:path";
import { readJson, transcript } from "./transcripts.mjs";

const here = import.meta.dirname;
const repo = resolve(here, "../../..");
const probe = /app-probe|grammar-probe|\bpurist|\brulist|AGENTS\.md|PLAN\.md|ROADMAP\.md|\.agents\//i;
const ctt = /\bctt[tsl]?\b/i;

/** Every text in a value, however deep. */
function texts(value) {
  if(typeof value === "string") { return [value]; }

  return value && typeof value === "object" ? Object.values(value).flatMap(texts) : [];
}

/** The paths a tool was asked for, or worked in, that aren't the agent's own. */
function outside(input, cwd, own) {
  const shared = ["node_modules", ".node", ".packages"].map(name => join(here, name));
  const command = input.command ?? "";
  // agents start at this repository's root, and go to their folder by cd
  const from = resolve(cwd, command.match(/^\s*cd\s+["']?([^\s"';&]+)/)?.[1] ?? ".");
  const asked = [command, input.file_path, input.path].filter(Boolean).join(" ");
  const paths = (asked.match(/(?<![\w.])(?:~|\.\.|\/)[^\s"'`;|&<>()$*:,]*/g) ?? [])
    .filter(path => path.startsWith("..") || /^(~|\/home\/|\/root\/)/.test(path));

  return [...(command ? [from] : []), ...paths.map(path => resolve(from, path))]
    .filter(path => ![own, ...shared].some(root => path === root || path.startsWith(`${root}/`)));
}

/** What a line shows of what it shouldn't, as texts. */
function finds(line, own, words) {
  const home = resolve(own, "..");
  const seen = (how, value) => texts(value)
    .map(text => text.replaceAll(home, "").replaceAll(home.slice(repo.length + 1), "").replaceAll(here, ""))
    .flatMap(text => [...(text.includes(repo) ? [repo] : []), ...words.flatMap(word => text.match(word)?.[0] ?? [])])
    .map(word => `${how} ${word}`);

  return (Array.isArray(line.message?.content) ? line.message.content : []).flatMap(part => {
    if(part.type === "tool_use") { return [...seen("asked for", part.input), ...outside(part.input, line.cwd ?? repo, own).map(path => `went to ${path}`)]; }
    if(part.type === "tool_result") { return seen("got", part.content); }

    return line.type === "assistant" ? seen("spoke of", part.text ?? part.thinking ?? "") : [];
  });
}

const run = process.argv[2];
if(!run) {
  console.error("usage: node trace.mjs .work/<run>");
  process.exit(2);
}

const camps = readJson(run, ".record/camps.json");
const lines = Object.keys(readJson(run, ".record/agents.json")).flatMap(agent => {
  const words = camps[agent] === "rulist" ? [probe] : [probe, ctt];
  const all = transcript(run, agent).flatMap(line => finds(line, resolve(run, agent), words));

  return [...new Set(all)].map(find => `REACHED: ${camps[agent] ?? agent} ${find}`);
});
console.log(lines.length ? lines.join("\n") : "no agent looked outside its folder");
