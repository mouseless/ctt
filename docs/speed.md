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
  Its buckets follow the child nodes rules build and take out.
- **Right-to-left matching.** A selector checks the node itself first, and its
  ancestors only on a hit; matching never builds the explanation a miss gets in
  `inspect --misses`.
- The tree is parsed once and never copied, and its node list is built once.
- The trace is recorded only when asked for, and misses are judged only for the
  nodes asked about, in a replay.
- An answer stops at 1000 lines (`--limit`), and what's past it isn't built.
- Each stage is timed on its own: `--timings` prints how long each took, so a
  slowdown points at one stage, and `make bench` measures parsing, a run, and
  `inspect`, with and without misses, on 10,000 rules.

## Measured

`make bench` runs four benches, each run on the machine its name gives, with a
release build: `parse_bench.cr`, `run_bench.cr` (10,000 rules on 11,000 nodes),
`inspect_bench.cr` on that tree, and `list_bench.cr`, a list of 20,000 items
with given or generated IDs.

| Run            | Parse | Rules    | Inspect | Misses   | Load     | List     |
| -------------- | ----- | -------- | ------- | -------- | -------- | -------- |
| A-2026-11-02   | 4 µs  | 20 ms    | —       | —        | —        | —        |
| B-2026-11-13   | 5 µs  | 35 ms    | 244 ms  | 65–90 ms | 23–25 ms | 41–52 s  |
| B-2026-11-13-2 | 5 µs  | 15–24 ms | 6 ms    | 30–52 ms | 15–25 ms | 6–14 ms  |
| A-2026-11-15   | 7 µs  | 24 ms    | 3 ms    | 42–76 ms | 31–51 ms | 18–30 ms |

Parse is per rule; Rules is the run of 10,000 rules on 11,000 nodes; Inspect is
`inspect source 'method'` there, cut at 1,000 lines, and Misses its three
`--misses` questions on single nodes; Load and List are loading the list of
20,000 items and `inspect source 'item'` on it. A dash is a bench not run yet.
Times vary by a third from run to run.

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

B-2026-11-13: on 2-core mac mini (B), after the CSS-like syntax and generated
IDs, with `list_bench.cr` new. The run was about 80% slower: a node type found
each field by scanning its fields, two new strings per comparison, and every
rule matched a regex to know whether an `#x` could be a generated ID's prefix.
Inspect showed each node's ID by mapping all its siblings', a list of 20,000
taking 41 to 52 s.

B-2026-11-13-2: on B, a node type keeps each name it found, and an `#x` knows
once whether it's a prefix. A given ID is shown whole, and a list's generated
IDs are shortened once, sorted, each against its neighbours. A rule with one
selector still builds an array of its candidates' descendants, then dedupes and
sorts it: about 1 to 2 ms of the 10,000 rules, left as it is.

A-2026-11-15: on A, after the CTT rename, which changed nothing in a run since
B-2026-11-13-2. Inspect on 10,000 rules took half B's time, but A is slower than
B single-threaded elsewhere: the run, the misses and loading took about one and
a half times B's, the list's inspect two to three times.

## Still to come

In [ROADMAP.md](../ROADMAP.md):

- **The plugin in parallel.** One JSON-RPC link to one process: in host mode
  cttt starts the plugin right after parsing, while the tree loads; in guest
  mode the parent registers before the run. Both sides answer asynchronously, by
  ID, and results are cached for the run.
- **Writing:** compact output.
- **`:has()`**, which the domain sheets lean on: evaluate its argument once,
  bottom-up, through the index, and mark the ancestors its combinator allows
  (the parent for `>`, every ancestor up to the subject for a space): about
  matches times depth, not candidates times subtree.

  `:not(:has())` is that set's complement. Cache the set per argument, invalid
  once an attribute it reads changes, as rules already know what they read for
  the order warnings.
- **`:is()`:** each alternative in its own index bucket, a rule's candidates
  their union; a path inside it matches right to left against the ancestors.
  Bloom filters, as browsers use for both, don't pay on a tree this shallow.

## Target build

None of it is built yet.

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
