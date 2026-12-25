// Reads a run's transcripts, one for each agent, as .record/agents.json names
// them: { "a": "<path>", "b": ..., "product": ..., "backend": ... }.
import { readFileSync } from "node:fs";
import { join } from "node:path";

export const readJson = (...path) => JSON.parse(readFileSync(join(...path), "utf8"));

/** An agent's transcript, line by line. */
export function transcript(run, agent) {
  return readFileSync(readJson(run, ".record/agents.json")[agent], "utf8")
    .split("\n")
    .filter(line => line.startsWith("{"))
    .map(line => JSON.parse(line));
}

/** What was said to the agent on a line, if anything was: its own memory, condensed, isn't. */
function told(line) {
  if(line.type !== "user" || line.isCompactSummary) { return ""; }

  const content = line.message.content;
  if(typeof content === "string") { return content; }
  if(content.some(part => part.type === "tool_result")) { return ""; }

  return content.filter(part => part.type === "text").map(part => part.text).join("\n");
}

/**
 * A camp's transcript in turns, each from a message to its answer, listed by
 * item. An item begun over counts from there.
 */
export function turnsByItem(run, camp) {
  const items = [];
  for(const line of transcript(run, camp)) {
    const text = told(line);
    if(/^The (first|next) item:$|accepted and committed\. The next item:$/m.test(text)) { items.push([]); }
    if(/^Begin the item over\b/m.test(text)) { items.at(-1).length = 0; }
    if(text) { items.at(-1)?.push([]); }
    items.at(-1)?.at(-1).push(line);
  }

  return items;
}
