---
name: swarm-review
description: Swarm independent reviewers on a change until it scores 10/10 with every juror, then dogfood it like the operator who depends on it. Use when user says review, jury, panel review, second opinion, ask other models, swarm this, or before babysitting a PR to merge.
---

# Swarm-review

One reviewer is a sample. Two or three cheap reviewers cost less than one bad merge. Fuses a review loop (author vs fresh reviewer, until 10/10) with jury-style multi-model agreement reached through native delegation (opencode, herdr, or T3 Code — never hardcoded model names, they rot), fixed up under the step-4 fix loop, and closed by a `dogfood` gate that proves the change live.

## Rules

- Review code that already passes its checks. Run `dogfood` step 5 (prove-it loop) first; never review red code (exception: user explicitly asks to throw it away).
- Reviewers change nothing. They output verdict + findings only, plus append one line to the one-stop score log every round (no separate files per juror).
- Quorum is 10/10: every juror must say APPROVE with score 10/10 **in the same, latest round**. Scores never carry over between rounds — a 10/10 from round N is void the moment round N+1 starts. Every new round re-runs ALL jurors against the new diff from scratch, even jurors who gave 10/10 previously. A round passes only when every juror's verdict for that round number is APPROVE 10/10. There is no round cap: loop until 10/10 across the board. Checkpoint: every 4 rounds without 10/10, report scores + what still blocks, and continue only on the user's go-ahead (this bounds cost without lowering the bar).
- Scope is the diff only (`jj status` short + merge-base diff). Unrelated files are out of scope and must not be touched.

## Steps

### 1 - Ready the change

`jj status` (clean except intended files), find base (`jj log --limit 5` or merge-base vs `origin/main`), run covering checks once. Write goal in one sentence + out-of-scope list.

Done when: goal sentence, file list, and green check output are all stated. Red checks = stop, fix first.

### 2 - Pick the jurors (native delegation, never model names)

Route the jury through the delegation native to where you are running — do not name specific models or versions:

- **In herdr:** spawn sibling reviewer agents (`herdr agent start <name> --kind <kind>`, then `herdr agent prompt <name> "<brief>"`; see `herdr` skill). **A kind is a CLI, not a model** — two panes of the same kind can be the same model, so kinds alone are not diversity. Seat by the family rules in 2b, and if the runner cannot select a model per pane, say so instead of claiming a jury. Herdr agents are peers — nothing reports back on its own, so the brief names a return address (your agent name) and orders each juror to deliver its verdict + findings by prompting you directly (`herdr agent prompt <author-name> "<verdict + findings>"`). A juror is done when its opinion lands in your thread — no files, no polling.
- **In T3 Code:** use the native MCP delegation tools — call `orchestrator_capabilities` once per thread, then one `delegate_task` per role below (brief, findings, objections). Every re-check is a new `delegate_task`; follow a running delegate's `next`, never poll; `task_cancel` anything you replace.
- **Every juror runs unrestricted.** Launch jurors with permissions bypassed — `--dangerously-skip-permissions` (Claude Code), `approval_policy = "never"` + `sandbox_mode = "danger-full-access"` (Codex), all `permission` entries `allow` (opencode), flags passed through `herdr agent start ... -- <flags>`. A juror that stops to ask for approval has failed the round: replace it, do not wait.
- **Otherwise (not in herdr or T3 Code — e.g. in opencode):** spawn reviewer subagents, one per roster family, picking that family's current model (see `opencode-cli` skill: `opencode agent create --mode subagent --model ...` / `opencode run`), one subagent per role below.
- **No supported runner: stop and report.** Sequential same-model runs are not a jury — say which runner is missing instead of faking agreement.

Pick the jury by task type — the classes are defined in 2b:

- **Code / backend change:** `reasoner` + `generalist`. Add `security` when the diff touches auth, config, email, URLs or file handling. Add `simplifier` when the change adds more than it removes.
- **UI / visual change:** seat **every class** — `reasoner`, `security`, `generalist`, `simplifier`, `pragmatist` — five seats, five different families from the seven-family roster. A UI diff breaks logic, trust boundaries, simplification and feel in the same change, so there is no two-juror version of a UI review.
- **Anything where a class has no distinct family left, or its family is unreachable:** say which class you dropped, in the report, before review starts. Dropping a seat is allowed; substituting a model outside the roster is not.

Jurors review with their eyes, not just the diff. Each UI juror opens a `dogfood` session (steps 1-2: fresh build, `boaz` screenshot for desktop / `mishpat` screenshot for web) and scores surfaces from pixels. A UI verdict without fresh captures is not a verdict — no screenshots, no APPROVE.

Done when: the task type is named, the delegation route + juror roles are named before any review starts.

### 2b - Jury families and classes (families live here, model IDs never do)

**Families** — these seven lines are the roster, and the roster is closed: a juror comes from this list or does not sit. Never write a version or a full model ID in this file.

- **subq line** — leads the review bench on gate; catches blockers the other families miss, with the tightest noise ratio on the board
- **hy4 line** — strong blocker coverage at high precision; its flash variant is second on the bench by gate
- **deepseek line** — highest recall on the bench; surfaces the most real defects and accepts the extra noise that buys
- **gemini line** — long-context reader; strong on breadth, weak on citation discipline (verify any file:line it gives you)
- **muse line** — strong generalist, keeps verdict format, slow and token-hungry
- **mimo line** — highest practical findings per 1,000 lines reviewed; near-zero theoretical noise
- **gpt line** — highest citation validity; precise but narrow unless given a large diff

A family is not a vendor and not a version. `subq`, `hy4`, `deepseek`, `gemini`, `muse`, `mimo`, `gpt` are all the identification this file carries. The roster comes from the review bench results in `~/harness-sessions/review-benchmark/recalc.json`; recheck that file before changing which families are on it.

**Classes — what a juror must be able to do:**

| class | judges | seat it when |
|---|---|---|
| `reasoner` | deep multi-step logic, cross-file invariants | correctness-heavy change |
| `security` | trust boundaries: auth, injection, secrets, SSRF, uploads, user-controlled fetches | diff touches auth, config, email, URLs, file handling |
| `generalist` | balanced and cheap at volume | always |
| `simplifier` | prefers deletion; flags dead, duplicated, speculative code | after any large addition |
| `pragmatist` | ignores theoretical exploits; judges user-visible breakage | UI/UX-shaped change |

**UI and visual changes: seat every class at once.** A UI diff can break logic, trust boundaries, simplification and feel in the same change, so do not trim the jury to "visual fidelity + interaction." Seat `reasoner`, `security`, `generalist`, `simplifier`, `pragmatist` — five seats, five different families — and give each the same fresh captures. Fewer seats only when a family is unreachable and no roster family is left to reseat; say which class you dropped.

**Discovery — read what the runner reports, never invent an ID.** Discovery only translates a family into that family's current model id for this run; it never widens the roster:

- opencode: `opencode models --verbose`
- pi: `cat ~/.pi/agent/models-store.json`
- herdr: `herdr agent list` — **a kind is a CLI, not a model**; two panes of one kind can be the same model, so kinds alone are not diversity
- T3 Code: `orchestrator_capabilities`

**Seating rules:**

1. **One family per seat.** Two seats from the same family is one juror wearing two hats.
2. **Seat only the seven listed families.** The roster is the complete set of models a review may call: `subq`, `hy4`, `deepseek`, `gemini`, `muse`, `mimo`, `gpt`. A model outside it never reviews, even when the runner offers it. When a family is unreachable in this run, drop that seat and name the class you lost; do not substitute another model for it.
3. **Match class to risk** (table above). For UI, seat all five classes, drawing from the roster and reseating from the two families left over when a seat collapses.
4. **Prefer a family that has actually reviewed well before.** Keep a two-line note in the PR body or score log naming which family filled which class and what it caught. If a family keeps producing theoretical findings instead of reachable bugs, drop it from that round's seating — that judgement belongs in your log, not in a scoring formula.
5. **Probe only when a family is unknown.** If you have never reviewed with a family, give it a small known-bad diff with a handful of planted defects and one clean file, and see whether it finds the defects without flagging the clean file. That is the whole test. No fixtures directory, no scoring machinery.
6. **Never seat the author of the diff.**

**Independence — verify on residuals, not consensus.** Raw overlap is the wrong test: two different families both catch the same obvious bugs.

- Drop findings caught by a **majority of seats**; consensus carries no identity signal.
- Compare the **residuals**. Collapse two seats only if residual overlap is >50% **and** their raw output reads near-identically. Either signal alone is not enough.
- On collapse: keep one seat and reseat a roster family not already seated; when every remaining family is taken, drop the seat and note the lost class in the report.

**Record the round** in the score log the skill already keeps: `round, class, family, practical, obscure, verdict, score`. Family, never model ID — an alias must not reset a family's history.

**Why this exists (99 recorded swarms):** 93 were the same model repeated — 15 of `x+x`, 10 of `x+x+x`, 7 of `x+x`. Repetition produced 14.45 practical findings per 100k tokens but repeated the same blind spot; the six genuinely mixed swarms produced **zero** theoretical findings. Coverage comes from families, not juror count.

### 3 - One brief for all jurors

Same prompt to every juror, standing alone:

```
Repo path: <cwd> | Base: <base rev> | Diff: <exact diff command>
Goal in one sentence: <goal>
Out of scope: <list>
Checks: <command + result>
Review only, change nothing. Reply: verdict APPROVE|CHANGES, score /10,
findings as: id severity(blocker|should|nit) file:line claim fix
UI rounds add per finding: evidence: <fresh screenshot path> (same build for every juror; stale captures are rejected)
Scoring bar (hold it ruthlessly): 10/10 means zero blockers, zero shoulds,
and every nit either fixed or explicitly waived with a reason. 9/10 with
open shoulds is CHANGES, not APPROVE.
```

Launch all jurors in parallel through the native calls from step 2 (each with its own context, tag, or session). Reap as results land: in T3 follow each delegate's `next`; in herdr each juror's prompted verdict arrives in your thread — log the score row at once. Streaming fix is allowed mid-round ONLY on files no still-running juror holds — never edit under an active review of the same checkout. A timeout or error is never approval.

Done when: every juror returned verdict + score + findings, or its failure is recorded as non-approval. Author appends one row per juror to the one-stop score log: `| round | juror/role | verdict | score | blockers | shoulds | top finding |`.

### 4 - Fix loop (until 10/10)

Fix loop — Orient (goal/state/gap/risks), Inspect every file before touching it, Decide one approach in a sentence, Act one atomic change at a time, Verify (tests + build + lint/type), Recover (read the full error, fix root cause, re-verify; stop the round and report after 3 failed recoveries on the same error). Fix blockers first, then shoulds, then ALL nits (nothing left open except nits explicitly waived with a reason the jurors accept). Smallest diff that satisfies all jurors; re-run `dogfood` step 5 on anything the fix touched. Re-send the SAME brief + new diff for the next round to EVERY juror — no carryover, no skips.

Done when: every juror says APPROVE with score 10/10 in the same latest round and the score log shows every round. Never settle for 9/10 — loop again. Every 4th round without 10/10, report the full score log + the blocking findings and wait for the user's go-ahead before burning more rounds.

### 5 - Dogfood the change (gate, not a bonus)

A 10/10 jury is necessary but not sufficient — reviewers read code, operators live it. Run the `dogfood` skill against the change before any handoff:

1. Follow `dogfood` steps 1-7 on the FRESH build with the fix applied, scoping the audit to every surface the diff touches plus one neighboring surface nobody re-checked.
2. The `dogfood` STRICT GATE applies unchanged: overall equals the MINIMUM surface score, advance only on 10/10.
3. Any dogfood deduction below 10/10 re-opens the step 4 fix loop (fix narrowly, re-run `dogfood` step 5), and the fix must go back through a full jury round (step 3) — a dogfood fix never skips re-review.
4. Record the dogfood scores table + evidence in the report and append it to `DOGFOOD.md` per the dogfood skill's step 7.

Done when: jury is unanimous 10/10 AND the dogfood run scores 10/10 on every surface with dual-channel evidence. A sub-10/10 dogfood run sends the change back to step 4, no matter what the jury said.

### 6 - Handoff (score log + PR body)

Report: full one-stop score log (every round, every juror), blocker/should/nit list with file:line and how each closed, fix commits, final dogfood step-5 evidence, dogfood scores table + evidence links + `DOGFOOD.md` entry. Only then hand to `babysitter` / `file-pr`. Never merge anything below the double 10/10 (jury + dogfood) as success — state FAIL + what still blocks 10/10 and where.

Hand the author a paste-ready PR body block (PR descriptions carry no attribution per `leaving-pr-comments`):

```md
## Jury (swarm-review)

| Round | Juror | Verdict | Score | Blockers closed |
|---|---|---|---|---|
| 1 | reasoner (muse) | CHANGES | 7/10 | 2/4 |
| 1 | generalist (deepseek) | APPROVE | 9/10 | 0/1 |
| 2 | reasoner (muse) | APPROVE | 10/10 | 4/4 |
| 2 | generalist (deepseek) | APPROVE | 10/10 | 1/1 |

## Dogfood

| Surface | Score | Evidence |
|---|---|---|
| <surface> | 10/10 | <path/link> |

## Commits

- <sha> <what changed>
```

The table is built from the score log — no new scoring at handoff, just formatting.
