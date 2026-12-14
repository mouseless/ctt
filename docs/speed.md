# Speed

The goal is any run under 100 ms on the reference machine (i9-11900H, 8 cores /
16 threads, 32 GB) for a mid-size project. The code is shaped for that from the
start; these choices are about structure, not tuning.

## In place

- **Interned names.** Every name becomes a number (`Names`), names that find
  each other sharing one, so matching compares numbers instead of strings.
- **A node index.** For each rule, `NodeIndex` picks the nodes that could match:
  by the most specific part of the selector's last compound (a given ID, then a
  node type), or the nodes below an ancestor named by ID, whichever is fewer.
  Its buckets follow the child nodes rules build and take out, removals dropped
  all at once when a rule next asks, and nodes without a given ID stay out of
  its names.
- **Stepped searches.** `select()` steps through its selector from the left:
  `>` reaches only a node's children, and a given ID finds them through the
  node's children by ID, kept until its children change. A search from `:root`
  takes its first step from `NodeIndex`'s buckets.
- **Right-to-left matching.** A selector checks the node itself first, and its
  ancestors only on a hit; matching never builds the explanation a miss gets in
  `inspect --misses`.
- The tree is parsed once and never copied, and its node list is built once.
- The trace is recorded only when asked for, and misses are judged only for the
  nodes asked about, in a replay.
- An answer stops at 20 lines, an agent's at 5 (`--limit`), and what's past
  it isn't built.
- Each stage is timed on its own: `--timings` prints how long each took, so a
  slowdown points at one stage, and `make bench` measures parsing, a run, and
  `inspect`, with and without misses, on 10,000 rules.

## Measured

`make bench` runs ten benches, each run on the machine its table gives, with a
release build: `parse_bench.cr`, `run_bench.cr` (10,000 rules on 11,000 nodes),
`inspect_bench.cr` on that tree, `list_bench.cr`, a list of 20,000 items with
given or generated IDs, `function_bench.cr`, each list function in a rule over
10,000 and 20,000 values or nodes, and `change_bench.cr`, compiling 10,000
rules, changing a tree's shape and a `:has()` crossing a ref on 2,000 items, a
`select()` across a ref to an ID on each, each timed with its prepare, which the
others leave out, and `target_bench.cr`, map rules building a page per type, on
it a button per method, a panel per group holding a text or number display per
property, and a data table per list, 43 components a page, on 250 and 2,500
types, `auto` implied, written, or beside target rules giving values, building
a node on every attached item or a button on one action in eight, or filling
lists of names attached beside them, and `tree_bench.cr`, loading one tree of
1,000, 10,000 and 100,000 nodes from a JSON file and from a `@source tree`
block, and `union_bench.cr`, on 10,000 and 20,000 values or nodes, map rules
attaching them to a `string | inner*` list, a `select()` of a mixed list, keys
given by a call, a position selector, `mark | string` calls, and a split list
written and asked about, and `relation_bench.cr`, a role taken back from a node
2,000 and 4,000 refs reach.

Parse is per rule; Rules is the run of 10,000 rules on 11,000 nodes; Inspect is
`inspect source 'method'` there, cut at 1,000 lines, and Misses its three
`--misses` questions on single nodes; Load and List are loading the list of
20,000 items and `inspect source 'item'` on it; Compile, Clear and Keyed are
`change_bench.cr`'s prepare of 10,000 rules reading an attribute none writes,
its run of `items: empty` on that list, and of a keyed child built on each of
its items, none with an ID; Sibling is its run of `first(select(& >
item#item0))` on each of 2,000 items, each holding 5 kids, and Root its run of
`first(select(:root item#item0))` on them; Target is `target_bench.cr`'s six
shapes on 10,000 types, each a page of ten buttons, and since B-2026-12-14 on
2,500, each a page of 43 components, as many nodes. A dash is a bench not run
yet. Times vary by a third from run to run.

### A

The reference machine: i9-11900H, 8 cores / 16 threads, 32 GB.

Reading and running:

|      Run | Parse      | Rules    | Inspect | Misses   | Load     | List     |
| -------: | ---------- | -------- | ------- | -------- | -------- | -------- |
|       #3 | 3.6–4.3 µs | 20 ms    | 5 ms    | 34–72 ms | 6–41 ms  | 21–26 ms |
|       #2 | 3.5–4.4 µs | 18 ms    | 10 ms   | 38–67 ms | 7–31 ms  | 22–39 ms |
| 26-12-06 | 4.8–5.8 µs | 27 ms    | 13 ms   | 47–78 ms | 8–31 ms  | 24–39 ms |
|       #2 | 3.6–3.9 µs | 18 ms    | 4 ms    | 34–72 ms | 30–63 ms | 18–44 ms |
| 26-11-30 | 3.4–3.7 µs | 16–19 ms | 4 ms    | 34–71 ms | 26–36 ms | 17–52 ms |
| 26-11-28 | 3.3–3.6 µs | 18–22 ms | 3 ms    | 34–70 ms | 7–25 ms  | 27–33 ms |
| 26-11-26 | 3 µs       | 17–19 ms | 3 ms    | 37–56 ms | 10–25 ms | 18–30 ms |
|       #2 | 7 µs       | 19 ms    | 3 ms    | 33–53 ms | 11–25 ms | 26–27 ms |
| 26-11-25 | 7 µs       | 18 ms    | 4 ms    | 45–57 ms | 12–25 ms | 25–27 ms |
|       #2 | —          | —        | —       | —        | —        | —        |
| 26-11-24 | —          | —        | —       | —        | —        | —        |
|       #2 | 7 µs       | 18–19 ms | 3–5 ms  | 36–63 ms | 10–26 ms | 27–31 ms |
| 26-11-23 | 7 µs       | 19 ms    | 4 ms    | 28–63 ms | 12–25 ms | 21–31 ms |
|       #3 | 7 µs       | 18 ms    | 3 ms    | 36–54 ms | 13–25 ms | 21–33 ms |
|       #2 | 7 µs       | 16–24 ms | 4 ms    | 38–66 ms | 19–32 ms | 19–46 ms |
| 26-11-21 | 8 µs       | 25–32 ms | 3 ms    | 45–81 ms | 17–34 ms | 18–56 ms |
| 26-11-15 | 7 µs       | 24 ms    | 3 ms    | 42–76 ms | 31–51 ms | 18–30 ms |
| 26-11-02 | 4 µs       | 20 ms    | —       | —        | —        | —        |

Changing and building:

|      Run | Compile    | Clear    | Keyed    | Sibling | Root   | Target     |
| -------: | ---------- | -------- | -------- | ------- | ------ | ---------- |
|       #3 | 213 ms     | 14 ms    | 20 ms    | 8 ms    | 10 ms  | 133–325 ms |
|       #2 | 183 ms     | 17 ms    | 28 ms    | 8 ms    | 8 ms   | 151–321 ms |
| 26-12-06 | 252 ms     | 13 ms    | 47 ms    | 16 ms   | 14 ms  | 151–228 ms |
|       #2 | 173–175 ms | 8 ms     | 31 ms    | 7–8 ms  | 7 ms   | 131–276 ms |
| 26-11-30 | 172–176 ms | 8 ms     | 30 ms    | 7 ms    | 7 ms   | 181–257 ms |
| 26-11-28 | 153–156 ms | 9–19 ms  | 17–28 ms | 7 ms    | 6–7 ms | 132–193 ms |
| 26-11-26 | 156–157 ms | 15 ms    | 23–24 ms | 7–8 ms  | 7–8 ms | —          |
|       #2 | 217 ms     | 8 ms     | 18 ms    | 7 ms    | 7 ms   | —          |
| 26-11-25 | 227 ms     | 8 ms     | 19 ms    | 8 ms    | 8 ms   | —          |
|       #2 | 212–216 ms | 12–16 ms | 26–30 ms | 6–7 ms  | 6 ms   | —          |
| 26-11-24 | 208–218 ms | 8–16 ms  | 18–27 ms | 6–10 ms | —      | —          |
|       #2 | 176–178 ms | 6 ms     | 14–20 ms | —       | —      | —          |
| 26-11-23 | 152–176 ms | 7 ms     | 14–29 ms | —       | —      | —          |
|       #3 | 150–163 ms | 7 ms     | 14–24 ms | —       | —      | —          |
|       #2 | 4.9 s      | 1.4 s    | 249 ms   | —       | —      | —          |
| 26-11-21 | —          | —        | —        | —       | —      | —          |
| 26-11-15 | —          | —        | —        | —       | —      | —          |
| 26-11-02 | —          | —        | —        | —       | —      | —          |

Functions, on 20,000 items, as under B:

|      Run | Values     | Nodes      | Sorts      | Growth   |
| -------: | ---------- | ---------- | ---------- | -------- |
|       #3 | 3.2–4.4 ms | 3.8–7.6 ms | 4.4–15 ms  | 1.4–3.8× |
|       #2 | 1.9–4.0 ms | 3.6–29 ms  | 3.5–14 ms  | 0.5–6.6× |
| 26-12-06 | 2.1–4.8 ms | 3.9–17 ms  | 7.4–19 ms  | 0.9–5.3× |

Trees, as under B:

|      Run | File 10k | Block 10k | File 100k | Block 100k |
| -------: | -------- | --------- | --------- | ---------- |
|       #3 | 8.7 ms   | 13 ms     | 97 ms     | 135 ms     |
|       #2 | 8.4 ms   | 13 ms     | 79 ms     | 127 ms     |
| 26-12-06 | 7.5 ms   | 13 ms     | 98 ms     | 141 ms     |

A-2026-12-06-3: one run of every bench after ctt: Build Relations' JSON Exit:
nodes keep no JSON, values are `Trees::Value`, refs hold their nodes. `with()`
on nodes left `function_bench.cr`, as `with()` refuses nodes since the gate
probe. Every bench now collects garbage before each timed step: a GC pause had
landed on one step of each run, `distinct()` on 20,000 values at 35 ms, and
`without()` on 20,000 nodes at 34 and 45, where alone it read 8 to 11. Against
A-2026-12-06-2: `inspect source 'method'` 5 ms against 10, Keyed 20 against 28,
compiling 213 against 183 and loading the given IDs 41 against 31; side by side
with the commit before JSON Exit, compiling read 191 against 188 and that load
35 against 32, alike. The rest read alike.

A-2026-12-06-2: one run of every bench, after the slowdown's fixes. ctt:
Selectors grew a simple selector from 144 to 392 bytes, as three kinds held a
whole function context or value; they hold it boxed now, 96 bytes, and a rule's
selectors are rebuilt only when they hold a scope. Against A-2026-12-06, back to
A-2026-11-30-2's: the run of 10,000 rules 18 ms against 27, parsing 3.5 to 4.4
µs a rule against 4.8 to 5.8, compiling 183 against 252, Keyed 28 against 47,
Sibling and Root 8 against 14 to 16. `inspect source 'method'` read 10 ms,
against 13 and 4; it reads 4 or 10 to 12 at any commit since A-2026-11-30-2,
unchanged by the fixes. Clear read 17 against 13, where a rerun read 8 that day.
The target's attached values took 321 ms against at most 228, not traced; at
1,000 types the target read as before ctt: Selectors. `distinct()` on nodes grew
6.6 times with twice the items, as on B. The rest read alike.

A-2026-12-06: one run of every bench, the first on A since A-2026-11-30-2, and
the first of `function_bench.cr` and `tree_bench.cr` there. Against it, past the
run-to-run third: `inspect source 'method'` 13 ms against 4, compiling 252
against 173 to 175, the run of 10,000 rules 27 against 18, Sibling and Root 14
to 16 against 7, Clear 13 against 8, Keyed 47 against 31, and parsing 4.8 to 5.8
µs a rule against 3.6 to 3.9. It agrees with B-2026-12-05's slowdown, which
`inspect` led there too. The rest read alike.

### B

Linux on Apple silicon, as `lscpu` reports it: 4 cores, 15 GB.

Reading and running:

|      Run | Parse      | Rules    | Inspect | Misses   | Load     | List     |
| -------: | ---------- | -------- | ------- | -------- | -------- | -------- |
|       #2 | 2.6–4.1 µs | 13 ms    | 4 ms    | 28–53 ms | 5–30 ms  | 13–19 ms |
| 26-12-14 | 2.5–3.7 µs | 16 ms    | 3–4 ms  | 30–55 ms | 9–40 ms  | 13–74 ms |
| 26-12-05 | 2.7–3.9 µs | 19 ms    | 9 ms    | 31–49 ms | 3–19 ms  | 15–16 ms |
|       #2 | 2.7–2.8 µs | 12–13 ms | 3 ms    | 27–47 ms | 3–16 ms  | 14–22 ms |
| 26-12-02 | 2.4–3.0 µs | 13–16 ms | 3–4 ms  | 31–54 ms | 4–18 ms  | 14–22 ms |
|       #2 | 2.2–2.5 µs | 10–16 ms | 2 ms    | 21–33 ms | 6–17 ms  | 11–18 ms |
| 26-11-27 | 2.2 µs     | 14 ms    | 2 ms    | 26–37 ms | 4–19 ms  | 15–20 ms |
|       #2 | 2.5 µs     | 14–16 ms | 2 ms    | 25–43 ms | 5–20 ms  | 14–23 ms |
| 26-11-26 | 5 µs       | 13–15 ms | 2–3 ms  | 28–41 ms | 9–21 ms  | 15–22 ms |
| 26-11-24 | 5 µs       | 14 ms    | 2 ms    | 27–39 ms | 8–18 ms  | 14–15 ms |
|       #3 | 5 µs       | 12–13 ms | 6–10 ms | 27–40 ms | 7–22 ms  | 14–20 ms |
|       #2 | 5 µs       | 20–22 ms | 2–3 ms  | 28–43 ms | 8–21 ms  | 14–21 ms |
| 26-11-23 | —          | 10–11 ms | 2 ms    | 23–39 ms | 8–20 ms  | 14–24 ms |
|       #2 | 5 µs       | 15–24 ms | 6 ms    | 30–52 ms | 15–25 ms | 6–14 ms  |
| 26-11-13 | 5 µs       | 35 ms    | 244 ms  | 65–90 ms | 23–25 ms | 41–52 s  |

Changing and building:

|      Run | Compile    | Clear  | Keyed    | Sibling | Root   | Target     |
| -------: | ---------- | ------ | -------- | ------- | ------ | ---------- |
|       #2 | 161–174 ms | 8 ms   | 24 ms    | 7 ms    | 6–7 ms | 160–348 ms |
| 26-12-14 | 216–218 ms | 16 ms  | 26–39 ms | 7 ms    | 6–7 ms | 273–539 ms |
| 26-12-05 | 119 ms     | 6 ms   | 12 ms    | 6 ms    | 6 ms   | 92–157 ms  |
|       #2 | 102–103 ms | 6 ms   | 16–18 ms | 5–7 ms  | 4–5 ms | 79–134 ms  |
| 26-12-02 | 104–110 ms | 7 ms   | 14 ms    | 5 ms    | 5 ms   | 88–182 ms  |
|       #2 | 92–94 ms   | 5–7 ms | 11–12 ms | 5 ms    | 4 ms   | —          |
| 26-11-27 | 94 ms      | 7 ms   | 13 ms    | 5 ms    | 6 ms   | —          |
|       #2 | 101–103 ms | 7–8 ms | 13–21 ms | 5–6 ms  | 5 ms   | —          |
| 26-11-26 | 157–167 ms | 6–7 ms | 14–15 ms | 6–7 ms  | 5 ms   | —          |
| 26-11-24 | 152 ms     | 7 ms   | 19 ms    | 5 ms    | 5 ms   | —          |
|       #3 | 118–122 ms | 5 ms   | 11–15 ms | —       | —      | —          |
|       #2 | 113–130 ms | 5–6 ms | 11–15 ms | —       | —      | —          |
| 26-11-23 | 103–104 ms | 5–6 ms | 15–16 ms | —       | —      | —          |
|       #2 | —          | —      | —        | —       | —      | —          |
| 26-11-13 | —          | —      | —        | —       | —      | —          |

Functions, on 20,000 items: Values is `concat()`, `join()`, `nth()`,
`distinct()`, `without()`, `with()` and `move()` on names; Nodes the last
five on items; Sorts `to-sorted()` and `sort()` on both; Growth each time on
20,000 items over its time on 10,000.

|      Run | Values     | Nodes      | Sorts      | Growth   |
| -------: | ---------- | ---------- | ---------- | -------- |
|       #2 | 1.9–3.3 ms | 2.6–5.7 ms | 3.4–14 ms  | 2.0–3.1× |
| 26-12-14 | 2.0–3.9 ms | 2.8–7.9 ms | 3.6–14 ms  | 1.9–3.2× |
| 26-12-05 | 1.1–2.8 ms | 2.1–4.9 ms | 2.1–6.6 ms | 1.1–6.1× |
| 26-12-04 | 1.3–4.7 ms | 2.0–9.8 ms | 2.7–11 ms  | 1.9–2.5× |

Trees, `tree_bench.cr` on 10,000 and 100,000 nodes: File is loading the tree
from a JSON file, Block from a `@source tree` block, each its parse and prepare.

|      Run | File 10k | Block 10k | File 100k  | Block 100k |
| -------: | -------- | --------- | ---------- | ---------- |
|       #2 | 9–12 ms  | 12–14 ms  | 103–111 ms | 141–151 ms |
| 26-12-14 | 13–14 ms | 17–18 ms  | 169–183 ms | 201–211 ms |
| 26-12-05 | 5.3 ms   | 9.3 ms    | 61 ms      | 98 ms      |

Unions, `union_bench.cr` on 20,000 values or nodes: Attach is a map rule
attaching them to a `string | inner*` list, `auto` implied or a text given on
each, and Built a node built on each; Mixed is a `select()` of a mixed list, its
nodes 5 deep; Keys is nodes keyed by a `split()` call, Position a rule on
`:nth-child()` among them, and Calls a `mark | string` call on each, single and
listed; Traced is texts written to a split list in a traced run, and Asked
`inspect source` on that list; Role is `relation_bench.cr`, a role taken back
from a node 4,000 refs reach.

|      Run | Attach   | Built     | Mixed | Keys     | Position |
| -------: | -------- | --------- | ----- | -------- | -------- |
|       #2 | 23–27 ms | 36 ms     | 29 ms | 26 ms    | 11–12 ms |
| 26-12-14 | 24–27 ms | 3.2–3.4 s | 30 ms | 28–29 ms | 12–15 ms |

|      Run | Calls     | Traced   | Asked    | Role       |
| -------: | --------- | -------- | -------- | ---------- |
|       #2 | 54–76 ms  | 65–66 ms | 12–13 ms | 7 ms       |
| 26-12-14 | 60–106 ms | 81–87 ms | 12–13 ms | 333–335 ms |

B-2026-12-14-2: two runs of every bench after Slow rows, each slow row of
B-2026-12-14 traced by sampling stacks in a small loop, `perf` being closed on
B. Against B-2026-12-14:

- A node built on every attached value took 36 ms against 3.2 to 3.4 s, and
  twice the items 2.2 times as long: the next child's ID check rebuilt the
  node's children by key after every child, and an appended child now joins
  them.
- A role taken back took 7 ms against 333 to 335: each take scanned every
  referrer of the node, and the schema now names the attributes that give a
  role. Twice the refs still take 2.6 to 2.9 times as long, an unlink searching
  the node's referrers.
- `inspect source 'item'` on generated IDs took 17 to 19 ms against 72 to 74:
  each item's shown ID scanned its siblings, and an owner now keeps its
  children's shown IDs by node.
- Loading a tree took 103 to 111 ms on 100,000 nodes against 169 to 183, a
  block's 141 to 151 against 201 to 211, and 9 to 12 on 10,000 against 13 to
  14: each value flattened its attribute's types to ask for JSON, the tree was
  indexed twice, relations were bound through an array per node, and refs were
  looked for on types that hold none. B-2026-12-05's 61 and 98 stay out of
  reach, the rest spread over the reader, the checks and JSON parsing, an
  attribute 288 bytes and a node 456 since; a pull reader in place of the JSON
  parse gained nothing and was dropped.
- Compiling took 161 to 174 ms against 216 to 218, and in a loop of prepares 87
  against 130, where the commit of 2026-12-06 read 74: `ShortNames` rewrote
  every rule in a schema with no inline type, the order warnings grouped every
  edit through arrays, and a node type was found by its keyword in a scan.
- Clear took 8 ms against 16, and in a loop 4 against 10, the older commit's 3:
  releasing roles walked every removed node though none was bound.
- The target took 160 to 348 ms against 273 to 539, and 13 to 28 on 250 pages
  against 20 to 38: a keyed lookup generated every built node's ID before any
  rule asked, and now builds on its first question.
- Keyed read 24 ms against 26 to 39, unfixed: in a loop 21 against the older
  commit's 10, spread over each node's build, no line leading.
- Loading the list took 5 to 30 ms against 9 to 40, and the 10,000 rules 13
  against 16. The functions, parsing, the misses, Sibling and Root read alike.

Measured beside, not in a bench: the five indices of
`lang/specs/83-data/indices.ctts` on each of 10,000 source nodes took a run 133
ms, 2.7 µs an index, against 0.6 without them; the sheet builds them once, on
the root, since.

B-2026-12-14: two runs of every bench, before any fix: the first since
B-2026-12-05, with ctt: Build Relations through ctt: Schema Blocks between, and
the first of `union_bench.cr` and `relation_bench.cr`. `target_bench.cr` builds
pages of 43 components since, 2,500 of them as many nodes as its 10,000 types
were. Against B-2026-12-05, past the run-to-run third: loading a tree took 13 to
14 ms on 10,000 nodes against 5.3 and 169 to 183 on 100,000 against 61, a
block's 17 to 18 and 201 to 211 against 9.3 and 98; loading the list 9 to 40 ms
against 3 to 19; `inspect source 'item'` on generated IDs 72 to 74 against 16;
compiling 216 to 218 against 119, Clear 16 against 6, Keyed 26 to 39 against 12;
the functions up to twice their time; the target 273 to 539 against 92 to 157,
and 20 to 38 on 250 pages. `inspect source 'method'` read 3 to 4 ms against 9.
Parsing, the 10,000 rules, the misses, Sibling and Root read alike. Twice the
items took a node built on every attached value 4.5 to 4.7 times as long and
the role taken back 3.9 times, both quadratic; the rest 1.5 to 3.0 times, the
position most. None traced yet.

B-2026-12-10: `function_bench.cr` on 1,000 items, before and after One container
for a list: a node's list of values is `Items` now, as a mixed union's is. Every
function read alike, 0.06 to 0.48 ms. A first try, rebuilding the list's value
on each read, read 1.3 to 3 times as slow on 10,000 items; `Items` keeps the
value it was written with since. `run_bench.cr` loads its schema as a file is
loaded since the schema and blocks' one pipeline.

B-2026-12-05: one run of every bench, the first since ctt: Selectors and ctt:
Functions, and the first of `tree_bench.cr`. A file loaded 1.6 to 1.8 times as
fast as a block: prepare parses the same JSON either way, and only a block is
read by the tokenizer first, as one token to find its end, 41 ms on 4.9 MB. That
stays: the tokenizer is the language's own, and a JSON reader in it would only
repeat what a JSON import already does. Against B-2026-12-02-2,
`inspect source 'method'` read 9 ms against 3, compiling 119 against 102 to 103,
and the target 92 to 157 against 79 to 134; not traced yet. The rest read alike.
Later that day, `change_bench.cr` gained a `:has()` crossing a ref on each of
2,000 items: 4.7 s, as the search walked the whole tree back from every node for
each item, then 4.4 to 4.9 ms once it stepped across the ref. Stepping made a
`select()` across a ref to an ID, `:root item::pal -> #item0` on each of 2,000
items, take 2.1 s, every item visited per call, where the index had found item0
first; with a given ID at its end, `select()` starts from the index again: 5.8
ms.

B-2026-12-04: three runs of the first `function_bench.cr`. Every function grew
with the list, none faster: twice the items took about twice the time, the
sorts too. Nodes cost more than values, `distinct()`, `without()` and
`to-sorted()` most.

### Writing

`make bench-write` runs `write_bench.cr`, apart from `make bench`, only to have
a figure to compare to: the target of `target_bench.cr`, its values given,
exported as one file, each write building the tree's JSON and printing it.

B-2026-12-14: two runs. 250 pages, 11,000 nodes and 671 KB, took 6 ms a write;
2,500 pages, 110,000 nodes and 6.7 MB, took 79 to 82, 0.03 ms a page, a third
of what building them takes.

### Utilities

`make bench-utils` runs each utility's bench, apart from `make bench`. Only a
work item adding or changing a utility's function runs them, and adds its row
here.

`wording_bench.cr` calls each `Ctt::Wording` function 200,000 times, on 6 names
repeated and on 10,000 distinct ones. It runs `words`, `kebab`, `title`,
`plural` and `without_words` (less 1,002 words) on one text of 40,000 words,
ASCII and not. Words is `words`; Cases the other nine cases; Plural is
`plural`, `singular`, `inflected` and `counted`; Others the rest; Long the
40,000-word text.

Wording, on B:

|      Run | Words      | Cases       | Plural     | Others     | Long          |
| -------: | ---------- | ----------- | ---------- | ---------- | ------------- |
|       #6 | 6.4–9.9 ms | 0.88–8.4 ms | 0.93–17 ms | 1.2–23 ms  | 0.13–6.8 ms   |
|       #5 | 6.5–12 ms  | 0.90–7.1 ms | 0.94–26 ms | 0.99–26 ms | 0.12–6.5 ms   |
|       #4 | 6.6–16 ms  | 0.88–10 ms  | 0.95–20 ms | 0.93–26 ms | 0.13–6.7 ms   |
|       #3 | 14 ms      | 0.90–8.1 ms | 0.98–20 ms | 1.0–23 ms  | 0.16–6.2 ms   |
|       #2 | 6.6–10 ms  | 0.92–8.1 ms | 0.97–21 ms | 0.98–25 ms | 0.12–6.5 ms   |
| 26-12-04 | 45–49 ms   | 73–137 ms   | 469–517 ms | 105–112 ms | 0.89 ms–5.1 s |

B-2026-12-04-6: two runs against B-2026-12-04-5, closing ctt: Functions, no
`Ctt::Wording` change between them. Every column sat within the run-to-run
spread.

B-2026-12-04-5: two runs against B-2026-12-04-3, after one `memoized` macro
took the place of each function's own cache. It expands to the same lookup, so
every memoized function timed as before; the rest moved within the run-to-run
spread.

B-2026-12-04-2: against B-2026-12-04, the first build of `Ctt::Wording`, whose
Others timed `without_words` alone. Splitting by character index was quadratic
on a non-ASCII text: its words took 3.1 s on 40,000 words, now 1.4 ms on byte
offsets. `without_words` checked every character against every cut: 1.5 s on
the ASCII text, 5.1 s on the other, now 1 ms in one pass. Each case, `plural`,
`singular`, `article`, `words` and `without_words` is memoized by its text, and
the rules by the word they change: 469 to 517 ms of regular expressions became
1 to 3 ms. The rest are left as they are: each costs about what a key built of
its arguments would, or calls one memoized.

### Notes

A-2026-11-30-2: on A, two runs of every bench, against A-2026-11-30, after
profiling the target build. Two pieces of bookkeeping, both new since
A-2026-11-28, made the slowdown: a list's attached items sorted into their
order after every build, two hashes and an array a page, and each attachment
added to its node's tried set, a set a page and 110,000 tuples hashed. The sort
now runs only when the list held items before the build, and the tried set
takes an attachment only on an error or when its item is removed. The target
built 10,000 types in 131 to 142 ms with `auto` implied against 181 to 220, and
191 to 203 with `auto` written against 221 to 255; the shapes with target rules
sat within the spread, 174 to 276. The rest read alike: loading the list 30 to
63 ms, once 63, compiling 173 to 175, the keyed build 31.

A-2026-11-30: on A, two runs of every bench, against A-2026-11-28, after target
rules building on attachments, a list's attached items sorted into their order,
and `target_bench.cr`'s three new shapes. The target build slowed: 181 to 255 ms
on 10,000 types with `auto` implied or written against 132 to 160, and 247 to
251 with target rules giving values against 176 to 193; the new shapes read
alike, 193 to 257, and 1,000 types took 15 to 21 ms against 13 to 18. Loading
the list took 26 to 36 ms against 7 to 25, compiling 172 to 176 against 153 to
156, and the keyed build 30 against 17 to 28; none traced, Target profiling
taking the target's. The rest sat within the spread: parsing 3.4 to 3.7 µs a
rule, the 10,000 rules 16 to 19 ms, the misses 34 to 71.

A-2026-11-28: on A, two runs of every bench, against A-2026-11-26, after map
rules and the depth-first target build, `target_bench.cr` new. Clear read 18.8
ms, then 9.2, and Keyed 27.7, then 16.8: no longer steadily slow, the second run
reading as A-2026-11-25's 8 and 18, so `change_bench.cr`'s one-shot timing
swings up to twofold; not traced. The rest sat within the spread: parsing 3.3 to
3.6 µs a rule against 3, the 10,000 rules 18 to 22 ms against 17 to 19,
compiling 153 to 156 against 156 to 157, the misses 34 to 70 against 37 to 56.
The target built 110,000 nodes on 10,000 types in 132 to 160 ms with `auto`
implied or written, and 176 to 193 with target rules giving values, ten times
its 1,000 types' 13 to 18 ms.

B-2026-12-02-2: on B, two runs of every bench, against B-2026-12-02, after seven
more fixes the hot paths showed: inspect parsing a selector before looking it up
as a ref ID, a node's containers made as first written, a value written as JSON
only for a history, the target walk's lighter situations and fewer copies, a
node's ref ID kept, a kebab form without regexes, and the binary starting on a
256 MB heap, which the benches, not starting through it, leave out. `inspect
source 'type#type4 method#method4'` read 0.07 ms against 1.1, loading the list
with generated IDs 2.8 to 3.2 against 3.9 to 4.7, compiling 102 to 103 against
104 to 110. The target built 10,000 types in 79 ms with `auto` implied against
88, 87 to 88 with values given against 108 to 120, 122 to 126 with nodes built
on every action against 155 to 182. The keyed build read 16 to 18 against 14,
but 40 runs in one process read 12.2 at best against 13.9 before the fixes: a
one-shot reading moves with where a collection lands. The misses read alike, and
the walk still hashes a built node's situation twice, into and out of its path.
Run as `cttt` on 10,000 types, nodes built on every action, the larger heap took
the run to 149 to 162 ms against 172 to 181, the peak memory 310 MB either way
against 407 before the fixes; on 1,000 types 53 MB against 36, on 100 types 10.8
against 9.2.

B-2026-12-02: on B, two runs of every bench, against B-2026-11-27-2, after
profiling A-2026-11-30-2's slowdowns and fixing three: refs read per text
skipped for a tree from one file, a node type's ID held on the node type, and
the tried set taking an attachment a target rule built on only on an error. Best
of 15 against the code before them, back to back: compiling 108 ms against 127,
loading the list 4.0 against 14.1 with generated IDs and 17.5 against 21.5 with
given ones, the keyed build 13.0 against 14.4; nodes built on every action, 134
against 140, best of 5. Against B-2026-11-27-2, compiling read 104 to 110
against 92 to 94, the keyed build 14 against 11 to 12, the misses 31 to 54
against 21 to 33; A-2026-11-28's code, built and run the same day, read 95 to
106, 12 to 13 and 27 to 41, best of 15, so most of it came before that code,
untraced. Since it, the misses' `type#type3::dangerous` read 33 against 27, and
`inspect source 'type#type4 method#method4'` 1.1 against 0.3, untraced. The
target built 10,000 types in 88 ms with `auto` implied, 108 to 120 with values
given, 155 to 182 with nodes built on every action.

B-2026-11-27-2: on B, two runs of every bench, against B-2026-11-27, after the
split into a shard per stage and the design fixes under it. Nothing slowed.
Loading the list with generated IDs took 6 ms against 4, and parsing 100,000
rules 2.4 µs a rule against 2.2, but the code from before the split, built and
run back to back with it, read the same: 6 to 7 ms and 2.4 to 2.5 µs. The rest
read faster or alike: the 10,000 rules 10 to 16 ms against 14, the misses 21 to
33 against 26 to 37, the list's inspect 11 to 18 against 15 to 20, compiling 92
to 94 against 94, Root 4 against 6.

B-2026-11-27: on B, one run of every bench, before the code was split into a
shard per stage, as the baseline for the split.

A-2026-11-26: on A, two runs of every bench, against A-2026-11-25-2, after the
target tree and B-2026-11-26-2's compile profiling. Parsing took 3 µs a rule
against 7 and compiling 156 to 157 ms against 217, as on B. Clearing the list
took 15 ms against 8, and the keyed build 23 to 24 against 18, both steady over
the two runs; Clear read 8 to 16 and 12 to 16 on A-2026-11-24 too, so it may be
the spread, not traced. The rest sat within it: the 10,000 rules 17 to 19 ms
against 19, the misses 37 to 56 against 33 to 53, loading 10 to 25 against 11 to
25, the list's inspect 18 to 30 against 26 to 27.

B-2026-11-26-2: on B, two runs of every bench, after profiling the compile
bench, whose prepare had grown from 103 ms on 11-23 to 157, first with function
calls, then root and custom properties. Half of it was the tokenizer, checking
each punctuation and comment opener through `each_char.with_index`, a heap
iterator per check per character; a block now walks it, allocating nothing, and
parsing takes 2.5 µs a rule against 5. `attribute_reads` ran on every rule to
learn whether it read anything, building nested arrays and a compound's types
for it; a yes-or-no `reads?` answers that now, and the reads fill one array, the
types found only for a compound that reads. A name's kebab and camel case are
kept once worked out, as its ID already was. Compiling took 101 to 103 ms, back
to 11-23's, the rest within the spread.

B-2026-11-26: on B, two runs of every bench, against B-2026-11-24, after the
target tree and the refactors under it: tree names as a strategy, preparing and
declaring an attribute as method objects, and the member order. Loading now
checks a hash entry's ID against its key and orders a file's errors by where
they stand, each finding carrying its path. All within the spread: the 10,000
rules 13 to 15 ms against 14, the misses 28 to 41 against 27 to 39, loading 9 to
21 against 8 to 18, the list's inspect 15 to 22 against 14 to 15; compiling took
157 to 167 ms against 152, and Sibling 6 to 7 against 5, at its edge. Built
alongside the item's first commit and run six times each, alternating, the two
match at the median: compiling 158 ms against 157, the list's inspect 17 and 22
ms against 16 and 20, loading 19 and 7 against 20 and 9; what rose since 11-23
came before this item.

A-2026-11-25-2: on A, one run of every bench after a declaration was classified
once, the checkers' and declarations' shared parts in `Checker` and
`AttributeDeclaration`, and two-way folder dependencies cut. Nothing moved past
a run's spread against A-2026-11-25: the 10,000 rules 19 ms against 18, the
misses 33 to 53 against 45 to 57, compiling 217 ms against 227, Sibling and Root
7 ms against 8.

A-2026-11-25: on A, one run of every bench after the refactor that groups the
code as the spec does. Nothing slowed past a run's spread. Against
A-2026-11-23-2 and A-2026-11-24-2, the 10,000 rules took 18 ms against 18 to
19, the misses 45 to 57 against 36 to 63, compiling 227 ms against 212 to 216,
and Sibling and Root 8 ms against 6 to 7. Clear and Keyed took 8 and 19 ms,
against 12 to 16 and 26 to 30. Loading the list took 25 ms with given IDs and
12 with generated ones, against the 31 to 33 and 17 to 26 that the refactor's
first attribute step had cost, as `Tree.children` no longer selects a node's
attributes twice.

B-2026-11-24: on B, every bench, against B-2026-11-23-3, after the function
refactor, the stepped search and the second probe round's fixes. Its first run
found a slowdown the suite can't: a generated ID now steps past a sibling's
given one, and it looked for that sibling among all the owner's children, so a
list of 20,000 items without IDs paid 20,000 squared. Finding `item#x4660e9`
took 2.1 s and every `change_bench.cr` prepare about 2.3 s. It now asks the
owner's index of children by ID, which `children_keyed` already kept: 9 ms and
28 to 34 ms. Against B-2026-11-23-3, the 10,000 rules took 14 ms against 12 to
13, the misses 27 to 39 against 27 to 40, inspect 2 ms against 6 to 10, all
within the spread; compiling took 152 ms against 118 to 122 and the keyed
build 19 ms against 11 to 15, at the edge of it. Sibling and Root, new on B,
took 5 ms each. The parse bench named its methods `delete-0`, a word starting
with a digit, which names now refuse; they're `delete0`.

A-2026-11-24-2: on A, after `:root`, a search from it new in `change_bench.cr`,
measured before and after its index step. Each item's
`select(:root item#item0)` walked the whole tree, some 44,000 nodes: 3.7 to 4.6
s. Its first step now takes `NodeIndex`'s bucket, by ID or node type, as rules
pick their candidates: 6 ms. The other shapes read as in A-2026-11-24.

A-2026-11-24: on A, after the function refactor, a sibling search new in
`change_bench.cr`, against the commit before it, built and run alongside on the
same tree. `select()` walked every node below its start and tested each, so on
a list of 2,000 items with 5 kids each, each item's `select(& > item#item0)`
tested 12,000 nodes: 427 to 470 ms. It now steps through the selector from the
left, `>` reaching only children, and a given ID found through a node's
children by ID: 6 to 10 ms.

Compile, Clear and Keyed read the same before and after, within the spread;
they sit above A-2026-11-23's because the bench's tree grew by those 2,000
items.

A-2026-11-23-2: on A, against the commit before rules must hit, built and run
alongside. B's cost paid once was a collection pause, landing in a render of
either version from run to run. With collection off, rendering took the same,
but building the answer took 1.0 to 1.2 ms against 0.7 to 0.8.

Every ask joined its nodes with its hash entries, a hash of 10,000 nodes, though
only misses read them; now only an ask with misses joins them. The trace kept a
rank per declaration twice, by rule and by rule and name; it now keeps a name's
only when it isn't the rule's first, its run allocating 39.5 MB against 41, the
old code's 39. A replay no longer records which rules hit.

Medians of ten runs: `method` 3.0 ms against 3.0, the misses summed 138 ms
against 135, within the spread. A list's inspect read 94 ms once, a collection
pause; with collection off, both versions took the same.

B-2026-11-23-3: on B, the run benches' rules saying `!optional`, as rules meant
to miss do, `change_bench.cr`'s too. Nothing slowed against B-2026-11-23: the
10,000 rules took 12 to 13 ms against 10 to 11, the misses 27 to 40 against 23
to 39, compiling 118 to 122 against 103, all within the spread. Inspect's first
ask took 6 to 10 ms in every run against 2, and later asks in one process 2.3
to 2.6 ms, as before: a cost paid once, not traced yet.

B-2026-11-23-2: on B, after rules must hit, against B-2026-11-23 built and run
alongside. The run of 10,000 rules doubled, and `inspect` on one node with it:
the run benches' rules read `.entity`, which no rule gives, so they hit no node
and failed the run with 10,000 `no-hit` errors.

B-2026-11-23: on B, A-2026-11-23's commit, before rules must hit, its parse
bench not run.

A-2026-11-23: on A, after the target gaps' built changes (a list where one value
goes, hashes a call gives merging, warnings kept with errors, written-order
warnings, a schema file under or over its blocks by written order, tree refs and
`null` items checked on load). Nothing slowed: every figure sits within
A-2026-11-21-3's spread. Clearing the list read 10.5 ms once, a collection
pause; four reruns took 6.8 to 10.6 ms, 7.4 at the median.

A-2026-11-21-3: on A, after fixing three paths quadratic on a dump-sized tree,
none of which the benches ran, now `change_bench.cr`, its before figures
A-2026-11-21-2's code. Compiling 10,000 rules that read an attribute no rule
writes took 4.9 s, the order warnings searching every declaration per read;
grouped by attribute, 150 to 163 ms, about half of it parsing. Clearing a list
of 20,000 items took 1.4 s, each node searched for in the tree and the index one
by one; batched, 7 ms. A keyed build on 20,000 items without an ID took 249 ms,
every rename searching all nodes without one, which shared the name index's
empty key; left out of it, 14 ms. Writing now streams the JSON into a file
renamed over the export, and a tree without refs builds no ref IDs. Left as they
are: a keyed entry searches its node's children, which costs only when many
rules key one huge list, and blocks nested some 10,000 deep overflow the
parser's stack, where sheets nest a few.

A-2026-11-21-2: on A, after hot-path fixes. Matching no longer builds the text
of a missed compound per candidate, only `inspect` does; an attribute selector
converts its expected value once, its matcher an enum; a name's number is
remembered as written, so a lookup builds no key; and descendants are walked
with a stack instead of arrays built per level, the index dropping removed nodes
in one pass. Medians of six runs: the 10,000 rules 18 ms against 28, the misses
summed 144 ms against 182, the list bench summed 133 ms against 142. Over ten
list runs, its inspect took 20 ms at the median with given IDs, against 30, and
32 with generated ones, as before; one run in ten put a 51 ms pause in a load.

A-2026-11-21: on A, after the source gaps, against A-2026-11-15's commit built
and run alongside. Nothing slowed: a whole list bench took 142 ms at the median
against 155, the misses 182 ms against 178. The list's inspect had read twice
its time, but only because a collection pause landed in it: the new tree ID
check, built when a tree's duplicate IDs became an error, made 12 MB of garbage
on 20,000 items, a hash and arrays per node. It now walks the tree without
collecting, at 0.3 ms instead of 1 to 2.5 ms and nothing allocated, and loading
allocates less than before. A pause still moves between a bench's stages from
run to run, so compare a bench's sum, not one figure.

A-2026-11-15: on A, after the CTT rename, which changed nothing in a run since
B-2026-11-13-2. Inspect on 10,000 rules took half B's time, but A is slower than
B single-threaded elsewhere: the run, the misses and loading took about one and
a half times B's, the list's inspect two to three times.

B-2026-11-13-2: on B, a node type keeps each name it found, and an `#x` knows
once whether it's a prefix. A given ID is shown whole, and a list's generated
IDs are shortened once, sorted, each against its neighbours. A rule with one
selector still builds an array of its candidates' descendants, then dedupes and
sorts it: about 1 to 2 ms of the 10,000 rules, left as it is.

B-2026-11-13: on B, Linux on Apple silicon, after the CSS-like syntax and
generated IDs, with `list_bench.cr` new. The run was about 80% slower: a node
type found each field by scanning its fields, two new strings per comparison,
and every rule matched a regex to know whether an `#x` could be a generated ID's
prefix. Inspect showed each node's ID by mapping all its siblings', a list of
20,000 taking 41 to 52 s.

A-2026-11-02: on reference machine (A), before the CSS-like syntax. A
dump-shaped tree (3,000 types, about 100,000 nodes, 4.5 MB) with five rules took
about 410 ms: prepare 230 (`JSON.parse` 35, building the tree 190), run 55,
write 130 for a 40 MB pretty-printed export.

Loading and writing the tree dominate, not rules; `make bench` builds its nodes
in memory, so it needs a dump-sized tree file to see this.

`make build` is a debug build, about 4 times slower: measure with `--release`.
Nested namespaces cost about 15% against flat types. Splitting the tree into
several files saves nothing in a cold run, since building nodes costs more than
parsing; it pays in a process that stays up (watch, guest mode) and with
incremental evaluation.

The playground, once built, is guessed at 30 to 70 ms (about 3,000 nodes, 400
rules, 15 pages): measure it with `--timings` on a full dump.

## Still to come

By expected gain, largest first, each a guess, none measured: on
B-2026-12-14-2's 2,500 pages, where the build alone, the Target row, takes 160
to 348 ms, writing 80, and compiling 10,000 rules 140. A whole run of them,
timed once from the sheet to the written file, three shapes three times each,
took 360 to 860 ms: prepare 130 to 210, the run 210 to 630, writing 30 to 220,
no garbage collected between the stages as the benches do.

| Idea                                                     | Expected gain |
| -------------------------------------------------------- | ------------: |
| [Incremental evaluation](#incremental-evaluation)        |    360–860 ms |
| [Memoized subtrees](#memoized-subtrees)                  |     80–170 ms |
| [Parallel subtrees](#parallel-subtrees)                  |     80–170 ms |
| Compiled sheets                                          |        110 ms |
| [Content-addressed exports](#content-addressed-exports)  |         80 ms |
| Compact output                                           |         20 ms |
| The lazy DFA of [top-down matching](#top-down-matching)  |         10 ms |
| Wording's caches                                         |   memory only |

Incremental evaluation gains the whole run when no input changed, else all but
the changed files' share. Memoized subtrees gain up to half the build, by how
often a subtree repeats, and parallel ones build 1.5 to 2 times as fast on 4
cores, the collector unsplit, on a large target only. Compiled sheets gain 110
of compiling's 140 ms on 10,000 rules, less with fewer. Content-addressed
exports gain up to all of writing, less the hashing, and compact output a
quarter of it. Entering a node is about 4% of the build, the lazy DFA's share.

In [ROADMAP.md](../ROADMAP.md):

- **Writing:** compact output.
- **Compiled sheets:** compiling reads the schema, never the data, and leaves
  a list of declaration records in memory, so each sheet's can be kept on disk
  between runs, as binary, keyed by a hash of its text, the schema, the layers
  and the version, and only a changed sheet compiled again. Each record writes
  itself field by field, names into one string table, node types looked up in
  the schema on load. The format is the easy part; what a sheet's compiling
  reads from other sheets is the work. On B-2026-12-14-2 the 10,000 rules
  compile in 140 ms past their 27 of parsing: sharing a rule's selector types
  and checkers among its declarations is guessed to bring that to 110, a cache
  to 20 or 30, and a parser slicing its input, as native CSS ones do, the 27
  to 5 or 10.
- **Wording's caches:** `Ctt::Wording`'s memo caches live as long as the
  process. A process that stays up (watch, guest mode) clears them per run, and
  parallel subtrees keep them per thread.

## Target build

Top-down matching is built, as a state set per node; the lazy DFA, memoized
subtrees, content-addressed exports, incremental evaluation and parallel
subtrees aren't yet.

### Top-down matching

The target is built from its root down
([transformation](../lang/transformation.md)), so its selectors match left to
right, as streaming XPath engines do, not right to left.

Before the run, every map and target selector compiles into one automaton, each
prefix of compounds a state: a descendant space keeps a state active at every
level below, `>` for one level.

Entering a node steps its parent's state set by the node's facts, read from its
source (type, `#x`, `.x`, `[x]`, only those some selector mentions); the states
reaching a selector's end are the rules that apply, so no declaration runs to
know them.

Built lazily as a DFA, each distinct state set interned to an integer and each
(state, facts) step memoized (Green et al., _Processing XML Streams with
Deterministic Automata_, 2004), a node's context is one integer: the selector
parts its ancestors left pending.

Today `Transforming::Automaton` keeps the state set as it is, the prefixes
matching at a node and those still open below it, and interns each distinct set
to an integer, its `id`; each step tests the compounds its prefixes wait for,
unmemoized.

### Memoized subtrees

Within a run: a method renders the same button and dialog on many pages. A
target value never reads upward, only the source, which is fixed before the
target is built, so a subtree is a function of its type, its source node and its
context state.

That key is known on entering the node: look it up before descending, a hit
copying the stored subtree and skipping everything under it, and store the
finished subtree on leaving.

A rule inside that depends on an ancestor (`page#orders field`) keeps its part
pending in the state, so the key differs where it must. `~` and positions read a
node's siblings, outside its subtree: a node whose own match uses them skips the
cache, its children still using it.

Keyed on the source node's Merkle hash rather than its ref ID, from its
attributes and its children's hashes, links as their ref IDs, computed once
bottom-up after the source rules, equal subtrees of different source nodes share
too.

### Parallel subtrees

A node's children never read each other: a target value reads only the fixed
source and what its ancestors pass down, and a parent builds its whole list
before any item goes deeper. So each sibling subtree can build on a core of its
own, fork-join, as work-stealing schedulers split recursive work.

Crystal's fibers run on one thread by default; a
`Fiber::ExecutionContext::Parallel` with a worker per core takes the subtrees,
on every platform the tool ships for. What a run shares today, the node index,
the history, the requests and the errors, is kept per subtree and merged in tree
order, so the tree, the messages and `inspect` stay the same whatever finishes
first.

It pays only on a large target: a small subtree builds faster than a fiber
starts, so it stays on its parent's fiber. It's switched on once the map and
target benches show the build's share of a run.

The collector takes a third of a target build on B, and 9 to 14% more goes to
zeroing what was just allocated; a parallel build splits neither, and its
marking already runs on 3 helper threads. So cutting allocation comes first.

### Content-addressed exports

Each shared subtree also gets a content hash, of what it writes, computed on
leaving it from its children's, and is written as its own file named by it
(`shared/a3f9c2.json`, as bundlers name `[contenthash]` assets), referenced from
where it's used: a Vue page reads the files it references.

A file whose name exists isn't written again, so a run writes only what changed.
The files form a Merkle DAG, as git's objects do: a changed subtree rewrites its
file and those on its path up, nothing else.

Named by hash, never by hand, as a name would promise a sameness a context rule
can break. Needs baked's page format to take a reference.

### Incremental evaluation

Between runs: keep each key and its result, a constructive trace in Mokhov,
Mitchell and Peyton Jones's _Build Systems à la Carte_ (2018), as Bazel keys an
action on its inputs' digests.

The key then holds the source node's Merkle hash, and the source a node reads
outside its own subtree (links crossed with `->`, `select(:root ...)`, function
results) is recorded and its hashes verified next run. Early cutoff: a node
rebuilt with the same content hash leaves its readers' keys unchanged.

Coarse to fine:

- one hash of all inputs skips the run
- content hashes leave unchanged files unwritten
- per page, in a process that stays up (watch, guest mode)
- per node, only if those aren't fast enough

The dump helps: one model file per assembly, rewritten only when its MVID
changes.

> [!NOTE]
>
> Consider using Ref ID for that. so same full-id must have the same subtree. If
> generated ID calculation guarantees the uniqueness of subtree, then this work
> can be done through IDs. In other words, consider using Ref ID to keep the
> unique value instead of creating another internal field.
