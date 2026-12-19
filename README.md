# skills — global agent skills

Engineering skills for an agent that has to finish work, not just talk about it: write code with restraint, grill a plan, hunt a real bug, diagnose a hard one, prove the change, and carry it to a merged PR.

## Install

```sh
# any agent that loads skills/
npx skills add Jemo69/skills

# or clone and link, which is how this machine uses it
git clone https://github.com/Jemo69/skills.git ~/skills
./install.sh
```

After cloning, run `wiring` once per repo so the skills know its test command, its base branch, and which local tools are optional.

Requires an authenticated GitHub CLI (`gh`) for the PR skills, and Node 18+ for `statechart` and `scripts/validate.mjs`.

## Skills

| Skill | What it does | Say to use it |
|---|---|---|
| `antialgorithm` | Stops the safe, average pick AI reaches for first: names, story, visuals, poster/page layout, slogans, copy. | "too generic", "boring", "cliche", "seen it before" |
| `babysitter` | Sits on an open PR until it merges or dies: conflicts, CI, reviewers, merge. | "babysit", "watch this PR until it merges" |
| `bcta-local` | Answers from real source of repos already cloned on this machine. | "use btca", "how does this library work in real code" |
| `boaz` | Tests desktop apps (Electron/GPUI/Qt) on an invisible display: screenshot, click/keys, MP4. | "boaz", "test this GUI app headless" |
| `catch-up` | Gets an old thread back into flow or clears it out: verify still-needed, then drop (close/cleanup/settle) or modernize + 15-second ELI5. | "catch up", "catch me up" |
| `close-out` | Full autonomy to a merged PR: finish, prove, review, file, babysit, merge. | "close out" |
| `code` | Writes or refactors production code with restraint: happy path first, parse once at the edge, every layer pays rent. | any feature, fix, or refactor |
| `computer-usage` | Orients the agent to this machine: tools, configs, available skills. | "what can I do here", start of a session |
| `design-system` | Unified UI router: Encase tactical black/white for web + plan pages, MHID token-driven minimal for native apps. | building/styling any UI, formatting plan HTML |
| `deslopify` | Strips AI-generated slop: dead controls, fake canvases, blocking modals, bloat. | "deslopify", "clean up AI slop", "productionize this" |
| `diagnose` | Hard bugs and perf regressions: build the loop, minimise, rank hypotheses, fix at a correct seam. | "diagnose", "debug this", "it won't reproduce" |
| `dogfood` | Uses the app like its most demanding operator: harsh-score, hunt bug class, fix, verify. | "dogfood", "harsh review", "10/10 loop" |
| `file-pr` | Files a PR on a non-default branch with outcome-focused title/body, after a novelty check and with readback. | "file-pr", "push this to a PR" |
| `gemini-frontend-design` | Designs and builds polished websites and web apps: layout, color, typography, custom imagery, motion. | "design a website", "redesign this web page" |
| `grill` | Interviews the user until the plan is unambiguous, one question at a time with a recommendation. | "grill me", before an underspecified change |
| `herdr` | Herds sibling panes/agents/workspaces: inspect, spawn, prompt, reap. | "herdr", "sibling agent", "background command" |
| `hill-climb` | Races N cheap attempts on a real metric, keeps winner, grafts losers' ideas. | "hill-climb", "benchmark", "make it faster" |
| `hunt` | Finds unreported, unowned bugs and perf wins, reproduces them, proves a fix, files nothing. | "hunt", "find an issue", "contribution idea" |
| `impeccable` | Designs/iterates production frontend: shape, critique, polish, live browser iteration. | "design", "redesign", "polish", "audit this UI" |
| `leanrea` | Reverse-engineers shipped software with plain CLI tools: bundles, binaries, APKs, pcaps. | "how does this app work", "extract versions/deps" |
| `leaving-pr-comments` | Attribution format for GitHub comments written on your behalf. | leaving any PR comment |
| `mishpat` | Drives headless Chromium via Selenium: assert, screenshot, record MP4. | "mishpat", "test this web page", "headless browser test" |
| `modernize` | Brings old PRs up to date (rebase onto latest). | "modernize", "rebase this PR" |
| `opencode-cli` | Recipes for driving OpenCode from CLI: run, serve, sessions, auth, plugins, ACP. | OpenCode CLI subcommand or headless/CI use |
| `reflect` | Mines the session for lessons and routes each to one skill edit. | "reflect", after repeated corrections |
| `slop-media` | Uploads screen recordings/screenshots, returns embed markdown for PR bodies. | "embed video in PR", "share a screenshot" |
| `slop-plan` | `plan` CLI: create, manage, publish HTML plans. Backing store for planner. | "publish a plan", "list plans" |
| `sol-loop` | Loops one second-model reviewer on your change, fixes the smallest thing, caps rounds at 3 (5 for risky diffs). | "sol loop" |
| `stage-it` | Same as close-out but leaves the PR open, never merges. | "stage it" |
| `statechart` | Checks a TLA+ model of state transitions and draws it as a Mermaid statechart with shortest bug paths. | "/statechart", "show this bug as a path through states" |
| `swarm-review` | Swarms independent reviewers to 10/10 with a one-stop score log + PR-body table. | "review", "second opinion", "swarm this" |
| `takeover` | Finishes someone else's PR, branch, or thread and preserves their credit. | "take over", "continue this abandoned PR" |
| `unslop` | Cuts AI tells from prose: dash connectors, rule-of-three padding, hedge stacking, metaphor nouns. | "unslop", "make this sound human" |
| `wiring` | Writes the repo's `## Agent skills` block: commands, base branch, optional tools. | first run in a new repo, "set up skills here" |
| `writer` | Writes in the builder voice: pragmatic, in-the-trenches technical prose. | "write an article / teardown / manual" |
| `writing-for-agents` | Reference for writing documents agents consume: skills, `AGENTS.md`, `CLAUDE.md`, pointer docs. | creating or editing skills, AGENTS.md, CLAUDE.md |

## How they connect

```
grill ── code ── diagnose ── hunt
          │         │          │
          └─────────┴──────────┴── dogfood (prove it on the real artifact)
                                    ├── boaz (desktop)
                                    ├── mishpat (web)
                                    └── slop-media (evidence embeds)

close-out / stage-it
  ├── dogfood (prove every change)
  ├── swarm-review (jury before filing)
  │     ├── dogfood (10/10 gate after jury)
  │     └── opencode-cli / herdr (spawn juror agents)
  ├── file-pr (novelty check, open, read back)
  └── babysitter (watch to terminal state)
        ├── leaving-pr-comments (replies, with attribution)
        └── slop-plan (visual status page, only on demand)

takeover ── modernize ── file-pr ── babysitter
hunt ── code ── dogfood ── file-pr        (only when the user asks to publish)
unslop ── every published body: PR, issue, docs, article
wiring ── every repo, once
```

Rule of thumb: capabilities live in exactly one skill; the rest point at it.
`dogfood` step 5 is the shared prove loop, `slop-plan` the shared publisher,
`leaving-pr-comments` the shared comment format, `herdr` the shared topology,
`code` the shared standard for the diff itself, `unslop` the shared edit pass on
the words around it.

## Validate

```sh
node scripts/validate.mjs
```

Checks frontmatter, `name` versus directory, description length, balanced code fences, relative links, README coverage, dangling references to retired skills, and the plugin manifest.

## License

MIT. Several skills are adapted from MIT-licensed work by Theo Browne, Lauren Tan, Akshar Patel, and Matt Pocock. Their notices are in [`NOTICE.md`](NOTICE.md).
