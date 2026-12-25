// Writes scoreboard.md from a run's scores, as score.mjs gives them.
//
//   node scoreboard.mjs .work/<run>    as close.sh does after each item
//   node scoreboard.mjs                the empty board, before a run
import { readFileSync, writeFileSync } from "node:fs";
import { basename, join } from "node:path";

const camps = ["purist", "rulist"];
const planned = 12;
const measures = {
  tokens: value => Math.round(value).toLocaleString("en"),
  seconds: value => `${Math.floor(Math.round(value) / 60)}m ${String(Math.round(value) % 60).padStart(2, "0")}s`,
  defects: value => String(Math.round(value * 10) / 10)
};

/** 100 for the camp that needed less, and its share of the other's for the other. */
function share(own, other, floor = 0) {
  return 100 * (Math.min(own, other) + floor) / (own + floor);
}

/** The mean of a camp's shares in tokens, time and defects, or of its items' scores. */
function score(row, camp) {
  if(row.items) { return row.items.reduce((all, item) => all + score(item, camp), 0) / row.items.length; }

  const [own, other] = [row[camp], row[camps.find(name => name !== camp)]];

  return (share(own.tokens, other.tokens) + share(own.seconds, other.seconds) + share(own.defects, other.defects, 1)) / 3;
}

function withoutTests(row, camp) {
  return row[camp].tokens - row[camp].tests;
}

function sum(rows, by = 1, names = Object.keys(measures)) {
  return Object.fromEntries(camps.map(camp => [
    camp,
    Object.fromEntries(names.map(name => [name, rows.reduce((all, row) => all + row[camp][name], 0) / by]))
  ]));
}

/** A table whose second column is text and the others figures. */
function table(...lines) {
  const widths = lines[0].map((_, column) => Math.max(3, ...lines.map(line => line[column].length)));
  const write = line => `| ${line.map((cell, column) => column === 1 ? cell.padEnd(widths[1]) : cell.padStart(widths[column])).join(" | ")} |`;
  const rule = `| ${widths.map((width, column) => column === 1 ? "-".repeat(width) : `${"-".repeat(width - 1)}:`).join(" | ")} |`;

  return [write(lines[0]), rule, ...lines.slice(1).map(write)].join("\n");
}

const pairs = (...names) => names.flatMap(name => [`${name}: P`, "R"]);

function scores(rows) {
  const items = Array.from({ length: Math.max(planned, rows.length) }, (_, index) => ({ number: String(index + 1), item: "", ...rows[index] }));
  const totals = [
    { number: "", item: "**Total**", ...(rows.length ? sum(rows) : {}) },
    { number: "", item: "**Average**", ...(rows.length ? { items: rows, ...sum(rows, rows.length) } : {}) }
  ];

  return table(["#", "Item", ...pairs("Score", "Tokens", "Time", "Defects")], ...[...items, ...totals].map(row => [
    row.number,
    row.item,
    ...(row.purist ? [
      ...camps.map(camp => `**${score(row, camp).toFixed(0)}**`),
      ...Object.entries(measures).flatMap(([name, write]) => camps.map(camp => write(row[camp][name])))
    ] : Array(8).fill(""))
  ]));
}

/** What the score leaves out. */
function besides(rows) {
  return table(["#", "Item", ...pairs("Broke", "Left open"), "R's rules", "Overrides"], ...rows.map((row, index) => [
    String(index + 1),
    row.item,
    ...["broke", "open"].flatMap(name => camps.map(camp => String(row[camp][name]))),
    String(row.rules.all),
    String(row.rules.overrides)
  ]));
}

/** The tokens without the tests the camps wrote for themselves. */
function untested(rows) {
  const lines = [
    ...rows.map((row, index) => ({ number: String(index + 1), ...row })),
    { number: "", item: "**Total**", ...sum(rows, 1, ["tokens", "tests"]) }
  ];

  return table(["#", "Item", ...pairs("Tests", "Tokens without")], ...lines.map(row => [
    row.number,
    row.item,
    ...[camp => row[camp].tests, camp => withoutTests(row, camp)].flatMap(value => camps.map(camp => measures.tokens(value(camp))))
  ]));
}

function chart(title, rows, value, top) {
  const none = Array(planned).fill(0);
  const lines = camps.map(camp => rows.length ? rows.map(row => Math.round(value(row, camp))) : none);

  return [
    "```mermaid",
    `%%{init: { "themeVariables": { "xyChart": { "plotColorPalette": "#3b82f6, #f97316" } } } }%%`,
    "xychart-beta",
    `  title "${title}"`,
    `  x-axis [${lines[0].map((_, index) => index + 1).join(", ")}]`,
    `  y-axis 0 --> ${top ?? Math.ceil(Math.max(1, ...lines.flat()) * 1.1)}`,
    ...lines.map(line => `  line [${line.join(", ")}]`),
    "```"
  ].join("\n");
}

const folder = process.argv[2];
const rows = folder ? JSON.parse(readFileSync(join(folder, ".record/scores.json"), "utf8")) : [];
const state = rows.length ? `Run \`${basename(folder)}\`, ${rows.length} of ${Math.max(planned, rows.length)} items` : "No run yet";
const board = [
  "# Scoreboard",
  `${state}. 🟦 is the purist (P), 🟧 the rulist (R).\n[Scores](README.md#scores) says how each figure is counted.`,
  chart("Score per item, 100 is best", rows, score, 100),
  chart("Output tokens per item", rows, (row, camp) => row[camp].tokens),
  chart("Seconds per item", rows, (row, camp) => row[camp].seconds),
  scores(rows),
  ...(rows.length ? [
    "## Without their own tests",
    chart("Output tokens per item, without tests", rows, withoutTests),
    untested(rows),
    "## Beside the score",
    besides(rows)
  ] : [])
];
writeFileSync(join(import.meta.dirname, "scoreboard.md"), `${board.join("\n\n")}\n`);
