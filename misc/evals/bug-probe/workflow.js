export const meta = {
  name: 'bug-probe',
  description: 'Probe the code changed since a commit, judge findings, fix each in 96-bugs, until two dry rounds',
  phases: [
    { title: 'Probe', detail: 'per round: one probe per lens' },
    { title: 'Judge', detail: 'per round: one agent; dedup, drop non-everyday cases, set aside lang questions' },
    { title: 'Plan', detail: 'lang questions into PLAN.md as they come' },
    { title: 'Merge', detail: 'once: the run\'s 96-bugs cases merged' },
    { title: 'Fix', detail: 'rounds 1-2 one agent per bug; from round 3 one agent per round' },
  ],
}

if (!args || !args.base || !args.date || !args.first || !args.item || !(args.lenses || []).length) {
  throw new Error('args: { base, date, first, item, lenses: [{ key, code, pages }] }; see README.md')
}

const BASE = args.base
const DATE = args.date
const SUFFIX = DATE.slice(2).replaceAll('-', '')
const FIRST = args.first
const ITEM = args.item
const TREE_CASE = `lang/specs/96-bugs/${FIRST}-${SUFFIX}`
const LENSES = args.lenses
const MAX_ROUNDS = args.max_rounds || 6

const FINDINGS = {
  type: 'object',
  properties: {
    bugs: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          title: { type: 'string' },
          sheet: { type: 'string', description: 'the full main.ctts that reproduces it, minimal' },
          command: { type: 'string', description: 'the cttt command run on it' },
          observed: { type: 'string' },
          expected: { type: 'string' },
          page: { type: 'string', description: 'lang/ page and section saying what is expected' },
          code: { type: 'string', description: 'file:line where it goes wrong' },
        },
        required: ['title', 'sheet', 'command', 'observed', 'expected', 'page', 'code'],
      },
    },
  },
  required: ['bugs'],
}

const VERDICTS = {
  type: 'object',
  properties: {
    verdicts: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          index: { type: 'integer' },
          keep: { type: 'boolean' },
          lang: { type: 'boolean', description: 'everyday use, but the pages do not settle it: a language decision' },
          duplicate_of: { type: ['integer', 'null'] },
          reason: { type: 'string' },
        },
        required: ['index', 'keep', 'lang', 'duplicate_of', 'reason'],
      },
    },
  },
  required: ['verdicts'],
}

const FIX = {
  type: 'object',
  properties: {
    status: { type: 'string', enum: ['fixed', 'not-reproduced', 'lang', 'conflicts', 'failed'] },
    case_folder: { type: 'string' },
    files: { type: 'array', items: { type: 'string' } },
    note: { type: 'string' },
  },
  required: ['status', 'case_folder', 'files', 'note'],
}

const FIXES = {
  type: 'object',
  properties: {
    fixes: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          index: { type: 'integer' },
          status: { type: 'string', enum: ['fixed', 'already-fixed', 'not-reproduced', 'lang', 'conflicts', 'failed'] },
          case_folder: { type: 'string' },
          files: { type: 'array', items: { type: 'string' } },
          note: { type: 'string' },
        },
        required: ['index', 'status', 'case_folder', 'files', 'note'],
      },
    },
  },
  required: ['fixes'],
}

const HOUSE = `
Repo: /home/cihan/Repositories/cihandeniz/ctt (CTT, the Cascading Tree Transformer, Crystal 1.22). Read AGENTS.md's
chain (.agents/generic.md, .agents/crystal.md, .agents/specific.md) first.
Sandbox: scratch only under tool/.tmp/; a hook rejects commands it reads as leaving the repo (python heredocs, odd paths),
so edit files with the Edit/Write tools. Never run git writes or make init; git reads only, as \`git -c safe.directory='*'\`.
The built binary is tool/bin/cttt; run sheets as
\`CTT_AGENT=0 tool/bin/cttt <dir> check|--dry|inspect source '<sel>' --color never\` on a dir holding main.ctts.

Know the whole project before your own part, as a local reading makes local mistakes:
1. The language, every page whole: \`find lang docs -name '*.md' -not -path '*/agents/*' -not -path 'lang/specs/*'\`,
   but for docs/speed.md, with ROADMAP.md. A page over a read's limit is read in parts, to its end.
2. The code: docs/architecture.md is its map. List tool/*/src, then read what your part goes through, stage by stage,
   parse to cli.
3. The corpus: \`grep -r -m1 'CASE:' lang/specs --include=main.ctts\` lists every case and what it's about. Read
   whole each one your part touches, in any group.
Skip none of it for being outside your part, and check what you conclude against the whole.
`

const scope = (l) => `Your scope is the code changed since commit ${BASE}, in your area: read
\`git -c safe.directory='*' diff ${BASE} -- ${l.code}\`, then the files around it. The pages for it: ${l.pages}.
${l.focus ? `${l.focus}\n` : ''}Look for behaviour that changed or that the new paths get wrong.`

const EVERYDAY = `Aim at everyday use: the sheets a mid-scale business application's team writes and runs daily, as
misc/evals/baked-coverage/ shows; skip contrived corners no such team would reach.`

const NOT = `A bug is a crash, wrong output, a valid sheet refused, an invalid sheet accepted, or a wrong error code. Not:
error wording, speed, style, refactors, anything ROADMAP.md lists as not yet built, or
anything the pages leave open.`

const probe = (round, l, known) => `${HOUSE}
You are a bug probe, round ${round}${round > 1 ? '; earlier rounds\' fixes are built into the binary' : ''}.
${scope(l)}
${EVERYDAY}
Write realistic sheets in that spirit that go through the changed code, run them, and find bugs: behaviour that
contradicts the pages. ${NOT} Already known, don't report again:
${known.length ? known.map((k) => `- ${k}`).join('\n') : '- none'}
Reproduce every bug on the binary with a minimal sheet in tool/.tmp/bug-r${round}-${l.key}-<n>/, then delete those dirs.
Report only bugs you reproduced. Edit no tracked file. Cite the page that says what is expected. Return an empty list if
none.`

const describe = (b) => `[${b.shard}] ${b.title}\nobserved: ${b.observed}\nexpected: ${b.expected}\npage: ${b.page}\n` +
  `code: ${b.code}\ncommand: ${b.command}\nsheet:\n${b.sheet}`

const CASE_RULES = `Repro it as a corpus case, only under lang/specs/96-bugs/, beside the earlier runs' cases, which stay
as they are. The shared sheet is ${TREE_CASE}/main.ctts with its tree.yml: create it if missing (opening
/* CASE: bugs the bug probes of ${DATE} found. */, schema, tree, rules, per .agents/specific.md's case style), else add
your lines to it, with a side comment naming the bug. A bug whose expectation is an error (error.yml) or that can't share
that sheet goes in the error case of its stage if one with the -${SUFFIX} suffix exists, else the next free number with
that suffix, its own main.ctts and expectation. Names stay literal and generic (parent, child), no domain words. Confirm
the case fails on the current binary.`

const NO_DRIFT = `No language drift: a fix only makes the binary do what the lang/ pages already state outright, and
changes no other behaviour. If the expected behaviour isn't stated outright by a page, or the fix would change behaviour
a page or an existing case shows, change nothing for it (revert anything you did) and mark it lang, saying what the pages
leave open.`

const GREEN = `Fix the code (TDD, no comments, 120-column lines, fix the root cause generically, no duplication). Rebuild
with \`CRYSTAL_CACHE_DIR=$PWD/tool/.tmp/crystal-cache make build\`, then run \`make test\` and \`make format\` with the
same prefix. Touch no other case under lang/specs/ and no lang/ page or doc. If an existing case fails with a fix, revert
that bug's code and case changes and mark it conflicts naming that case. If you can't get it green, revert it and mark
it failed.`

const known = []
const lang = []
const results = []
let written = 0
let merged = false
let found = 0
let dry = 0
let round = 0

const writePlan = async () => {
  if (written >= lang.length) return
  const fresh = lang.slice(written)
  written = lang.length
  fresh.forEach((q) => log(`lang question: ${q.title}`))
  await agent(`${HOUSE}
Add these language questions to PLAN.md as unticked subtasks of a **Bug probes** task under the ${ITEM} item (add that
task, unticked, at the item's end if it is missing), after any subtasks it has, one each, in PLAN.md's own style:
hard-wrapped at 80 columns, two-space indented \`- [ ]\` items, generic names only (no business-domain words). Each says
what the pages leave open and the behaviour seen, in a sentence or two. Edit nothing else.

${fresh.map((q) => `${describe(q)}\nwhy open: ${q.reason}`).join('\n\n---\n\n')}`,
    { label: `plan:r${round}`, phase: 'Plan', effort: 'low' })
}

const merge = async () => {
  if (merged) return
  merged = true
  await agent(`${HOUSE}
Merge the cases under lang/specs/96-bugs/ whose folder ends in -${SUFFIX} into as few as the corpus allows: one case
expecting a tree (${TREE_CASE}), and one case per stage for those expecting errors (a stage's errors share one error.yml;
a stage with errors hides the later stages, per .agents/specific.md). A case with placed files merges in only if its
files can live beside the others. Renumber those folders consecutively from ${FIRST}, each with the -${SUFFIX} suffix.
Keep every check, its side comment and its expectation; drop nothing; follow .agents/specific.md's case style; names
literal and generic. Leave the other runs' folders and everything outside lang/specs/96-bugs/ alone. Run
\`CRYSTAL_CACHE_DIR=$PWD/tool/.tmp/crystal-cache make test\`; it must stay green. Say which folders hold what.`,
    { label: 'merge', phase: 'Merge' })
}

while (dry < 2 && round < MAX_ROUNDS) {
  round++
  phase('Probe')
  const bugs = (await parallel(LENSES.map((l) => () =>
    agent(probe(round, l, known), { label: `probe:r${round}:${l.key}`, phase: 'Probe', schema: FINDINGS })
      .then((r) => (r ? r.bugs.map((b) => ({ ...b, shard: l.key })) : []))
  ))).filter(Boolean).flat()
  found += bugs.length
  log(`round ${round}: ${bugs.length} findings`)
  if (!bugs.length) { dry++; continue }

  phase('Judge')
  const listed = bugs.map((b, i) => `#${i} ${describe(b)}`).join('\n\n---\n\n')
  const judged = await agent(`${HOUSE}
You judge bug reports from probes. For each, decide whether it is everyday use: something the team of a mid-scale
business application would write in its sheets day to day. Ground that in misc/evals/baked-coverage/ (the baked sheets
and the conventions their code uses) and in how lang/ pages show the feature; a contrived corner is not everyday use.
No language drift is allowed: a bug is only behaviour the lang/ pages already state outright, so that the fix makes the
binary do what the pages say and nothing else. If the pages leave it open, imply it only loosely, or the fix would change
what a page or an existing lang/specs case says, it is not a bug: set lang true and keep false (if everyday use).
Drop a report whose pages allow the observed behaviour, and one that repeats an already known item; mark a duplicate
within this list with the index it repeats. keep is true only for an everyday, genuine, first-seen bug the pages settle.
You may rerun a sheet in tool/.tmp/judge-<n>/ (delete after). Edit no tracked file. One verdict per index.
Already known:
${known.length ? known.map((k) => `- ${k}`).join('\n') : '- none'}

${listed}`, { label: `judge:r${round}`, phase: 'Judge', schema: VERDICTS })
  const verdicts = judged ? judged.verdicts : []
  const fresh = (v) => v.duplicate_of === null && bugs[v.index]
  const kept = verdicts.filter((v) => v.keep && fresh(v)).map((v) => bugs[v.index])
  const asked = verdicts.filter((v) => !v.keep && v.lang && fresh(v)).map((v) => ({ ...bugs[v.index], reason: v.reason }))
  lang.push(...asked)
  bugs.forEach((b) => known.push(`${b.title}: ${b.observed}`))
  log(`round ${round}: ${kept.length} kept, ${asked.length} lang questions`)
  kept.forEach((b) => log(`kept: ${b.title}`))
  if (round >= 3) await writePlan()
  if (!kept.length) { dry++; continue }
  dry = 0

  phase('Fix')
  if (round >= 3) {
    await merge()
    const r = await agent(`${HOUSE}
You fix this round's bugs, one at a time, in the order given. Earlier fixers changed the tree; take it as it is. A bug
may already be fixed: check before you start on it.
${NO_DRIFT}
For each bug:
1. Reproduce it on the binary in tool/.tmp/fix-r${round}-<index>/; delete after. If it doesn't reproduce, mark it
   not-reproduced (or already-fixed) and go on.
2. ${CASE_RULES}
3. ${GREEN}
Return one entry per bug, by index, with its case folder and the files you changed.

${kept.map((b, i) => `#${i} ${describe(b)}`).join('\n\n---\n\n')}`,
      { label: `fix:r${round}`, phase: 'Fix', schema: FIXES })
    const fixes = r ? r.fixes : []
    kept.forEach((b, i) => {
      const f = fixes.find((x) => x.index === i) || { status: 'failed', note: 'no entry', files: [], case_folder: '' }
      results.push({ round, title: b.title, shard: b.shard, page: b.page, ...f })
      if (f.status === 'lang') lang.push({ ...b, reason: f.note })
      log(`round ${round}, ${b.title}: ${f.status}`)
    })
    await writePlan()
    continue
  }

  for (let i = 0; i < kept.length; i++) {
    const b = kept[i]
    const r = await agent(`${HOUSE}
You fix one bug. Earlier fixers may have changed the tree; take it as it is. Report:
${describe(b)}

${NO_DRIFT}
1. Reproduce it on the binary in tool/.tmp/fix-r${round}-${i}/; delete after. If it doesn't reproduce, change nothing
   and return not-reproduced.
2. ${CASE_RULES}
3. ${GREEN}
Return the case folder and every file you changed.`,
      { label: `fix:r${round}:${i + 1}`, phase: 'Fix', schema: FIX })
    const done = { round, title: b.title, shard: b.shard, page: b.page,
      ...(r || { status: 'failed', note: 'agent died', files: [], case_folder: '' }) }
    results.push(done)
    if (done.status === 'lang') lang.push({ ...b, reason: done.note })
    log(`round ${round}, fix ${i + 1}/${kept.length}: ${done.status}`)
  }
}
await writePlan()
if (dry < 2) log(`stopped at the ${MAX_ROUNDS}-round cap before two dry rounds`)

return { rounds: round, found, lang, results }
