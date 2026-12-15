---
name: file-pr
description: File a PR when the user says "file-pr" or asks to push work to a separate branch or bookmark. Confirm the branch, the intent, and that the work is new, then write an outcome-focused title and description and verify the PR exists.
---

# File PR

Run these steps in order. Each step ends when its completion criterion is met.

## 1 - Confirm the branch

You are on a branch that is not the default branch, and the base is the one the repo uses. If the work was committed on the default branch, create a branch now and carry the commits over.

Done when `git branch --show-current` returns a branch other than the default, and you can name the base branch.

## 2 - Verify the todos

Check the todo list. Everything is done or explicitly out of scope, and the tree has no stray debug output, scratch file, or commented-out block.

Done when every todo is completed or marked out of scope.

## 3 - Confirm the user's intent

This is the most important step. The code must meet what the user had in mind, not just the literal prompt. You know the intent from a goal the user stated, their approval of the work, or the skill they named.

Done when you can state the user's goal in one sentence and name the commits that satisfy it.

## 4 - Confirm the work is new

For a repo you do not own, or any PR against an upstream you did not just clone for this task:

- Read `CONTRIBUTING.md` and the PR template, and check recent merged PRs for title and description conventions.
- Search open and closed issues and PRs for the same symptom and the same symbols: `gh issue list --state all --search "<symptom>"` and `gh pr list --state all --search "<symbol>"`. Read the plausible matches.
- Confirm the branch is based on the latest upstream base. Rebase if not, then re-run the affected checks.
- Fork when you lack push access; push to the fork and open the PR against the upstream base.

Done when you can say "no existing issue or PR covers this, as of <time>" with the queries you ran, or you found the match and are telling the user instead of filing a duplicate.

## 5 - Review your own diff

Read the full diff once, as a reviewer. Look for pass-through layers, speculative branches, stale compatibility code, unrelated reformatting, and anything that conflicts with another open PR. Apply `code`'s review pass. If a change touches shared code another open PR also touches, say so in the description.

Keep proof out of this step; it has its own. Done when the diff contains only what the goal needs.

## 6 - Write the title

The title names the outcome, not the mechanics of the diff. One line, imperative.

```md
# Bad
feat(freenote): add rich-text (TipTap) editing mode

# Good
feat(freenote): FreeShow gains a WYSIWYG rich-text editor for projections
```

Done when the title would still be true after a reviewer rewrote the implementation.

## 7 - Write the description

Open with the problem, then the correction, then the proof. Keep it short enough that a reviewer reads all of it.

```md
## Why

<the observed problem, and who hits it>

## What changed

<the correction, in two or three lines; no file inventory>

## Proof

<the command, capture, or before/after result, and any limit>

Closes #<issue>
```

Rules:

- Paste the actual proof. Screenshots and video go through `slop-media`; a benchmark goes in a table with warmup, sample count, and spread.
- No attribution trailer in the description. Attribution belongs to comments, per `leaving-pr-comments`.
- Say what is unverified. A reviewer trusts a stated limit more than a claim of completeness.

Done when the description names the problem, the fix, the proof, and the issue it closes.

## 8 - Open it

Before creating, check for an existing PR on this head: `gh pr list --head <branch> --state all`. Reuse that PR instead of opening a second one. Then:

```sh
gh pr create --base <base> --head <branch> --title "<title>" --body-file <file>
```

Keep the URL the command prints. On a retry, reuse that URL rather than creating another PR.

Done when `gh pr create` returns a URL, or you can state the exact failure.

## 9 - Read it back

```sh
gh pr view <n> --json state,isDraft,baseRefName,headRefName,url,reviewDecision
```

Check that the state is OPEN, the base and head match step 1, the body rendered as intended, and the proof is visible. Fix the body with `gh pr edit` if it did not.

Done when you have read the PR back and it is open with the correct base and head. Do not report a PR as filed on the strength of a command that was supposed to work.
