---
name: sol-loop
description: Use when the user says "sol loop".
---

# sol-loop

Have one second-model reviewer look at your change in a loop before (or after) opening a PR. Make the smallest possible changes to satisfy the reviewer. Push back on scope creep. If the PR starts to grow meaningfully from review changes, stop immediately and check with the user.

## Reviewer

One reviewer at a time, read-only: no edits, no commits, no subagents.

- **Primary: deepseek line** — highest recall on the bench; it surfaces the most real defects and accepts the extra noise that buys. Verify its file:line citations before acting.
- **Fallback: gemini line** — when deepseek is unreachable; long-context breadth, weak citation discipline, so verify every file:line it gives you.

Never write a version or full model ID in this file. Discover the live ID at run time from the runner: `opencode models --verbose` (opencode), `cat ~/.pi/agent/models-store.json` (pi), `orchestrator_capabilities` (T3 Code). If no runner can reach either family, say so instead of faking the loop.

## Budget

- Up to 3 rounds; up to 5 when the diff touches security, auth, permissions, data loss, or concurrency, or if the user asks.
- Stop early if a round has no blockers and no shoulds, or if your edits are only docs, comments, formatting, or deleting redundant tests.
- Out of rounds is not approval: summarize both sides in two to three lines each and let the user decide.

## 1 - Scope

`jj status` (clean except intended files), find the base (`jj log --limit 5` or merge-base vs `origin/main`), run the relevant checks before sending for review. Write the goal in one sentence + out-of-scope list. Unrelated changes stay out of scope: stop and ask if they overlap.

## 2 - Review brief

Send this brief in round 1:

```
Review only. Do not edit, commit, comment on PRs, or start subagents.
Repo: <abs path> | Base: <base rev> | Diff: <exact jj diff command>
Intent: <1-2 sentences>
Out of scope: <scope>
Checks: <results; note missing or pre-failing>

Read surrounding code. Find real bugs, broken callers, or mismatches with intent.
Skip style unless it hides a bug. Favor the smallest change.
Flag unneeded code, guards, or low-value tests (say whether to delete, trim, or fold).
Only ask for a test if you name the realistic regression and why existing checks miss it.

Severity: blocker (intent is broken), should (real bug callers will hit), nit (everything else).
Reply format:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|nit] <file>:<line> <issue>. Fix: <suggestion>
```

## 3 - Handle findings

Verify each finding and its severity yourself. Rare edge cases, other paths, or bare "add a test" asks are nits no matter how they are labeled.

- **Agree:** make the smallest fix (prefer deleting or narrowing code over adding helpers, caches, or options) and prove it works. Keep a permanent test only if it clears the repo's testing bar.
- **Disagree:** reply with concrete evidence (`file:line`, test, or output).
- **Nit or out of scope:** decline in one line and note it as a follow-up.

Re-run checks and `jj diff --from <base> --stat`. If the PR grew meaningfully from review changes, stop immediately and check with the user before doing more.

## 4 - Follow-up rounds

Run another round only if a blocker or should is still open, or if behavior code changed after the last review.

Send a fresh review task (or follow up the saved subagent) with the original brief, what you fixed or disputed (with evidence), and the diff since the last round. Ask the reviewer to check only open findings and changed code, and mark each old ID as `resolved` or `still open: <reason>`.

## 5 - Finish

- **Approved:** no open blockers or should items on the current diff.
- **Stuck or out of rounds:** summarize both sides in two to three lines each and let the user decide. Hitting the round limit is not approval.

Nothing is pushed during the loop (jj keeps changes in the working copy). Share or push after approval only if asked. When this feeds a PR, add above the model blurb:

`Reviewed with sol-loop: <N> rounds with <family>. Verdict: approved.`

Summarize: rounds, family used, diff size before/after, what changed, declined findings, and whether you shared.
