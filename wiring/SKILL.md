---
name: wiring
description: "Set up a repo so skills work without the author machine: an Agent skills block in AGENTS.md, the commands they call, and which local tools are optional. Use when a repo has no Agent skills block, when the test command is unknown, or when the user says set up skills here."
---

# Wiring

The skills assume a few facts about a repo: the default branch, how to run the tests, how to run the app, how to file work, and which local tools exist. This skill writes them down once, in the place the next agent will read.

Run it in a repo that does not have an `## Agent skills` block yet, or when the block has drifted.

## 1. Inventory before asking

Read, do not assume:

- `git remote -v`, `git branch --show-current`, and the default branch from `git symbolic-ref refs/remotes/origin/HEAD`.
- `AGENTS.md`, `CLAUDE.md`, `README.md`, `CONTRIBUTING.md`.
- The test, lint, typecheck, and dev commands from `package.json`, `Makefile`, `justfile`, `pyproject.toml`, `Cargo.toml`, or CI config.
- Whether a `.agents/skills` or `.claude/skills` link already exists.

Done when you can state each fact or name it as missing.

## 2. Ask three decisions, one at a time

Present each with a recommendation first, then the options, then wait. Do not batch them.

**A. Where does work live?** GitHub issues, GitLab, a local markdown folder, or another tracker. `hunt`, `file-pr`, and `babysitter` read this.

**B. What are the four commands?** Test, lint, typecheck, and run. These go into the block so a skill never invents `npm test`.

**C. Which local tools are available?** Ask what the machine has, not what the repo needs. The optional set is:

| Tool | Skill | Fallback when absent |
|---|---|---|
| `herdr` | `herdr`, `swarm-review` | run jurors and watchers in the current thread |
| `plan` CLI | `slop-plan` | write the plan to a markdown file under `docs/` |
| `boaz`, `mishpat` | proof for desktop and web | assert from tests, record nothing |
| `slop-media` | PR evidence embeds | attach files with `gh pr comment --body-file` |

Done when all three answers are recorded in the conversation.

## 3. Write the block

Append to `AGENTS.md`, creating it if missing. Mirror it into `CLAUDE.md` only if that file already exists and does not `@`-import `AGENTS.md`.

```md
## Agent skills

- Default branch: `main`. Branch before committing.
- Test: `pnpm test`. Lint: `pnpm lint`. Typecheck: `pnpm tsc --noEmit`. Run: `pnpm dev`.
- Work lives in GitHub issues (`gh issue list`).
- Skills with local-only dependencies: `herdr`, `slop-plan`, `boaz`, `mishpat`, `slop-media`.
  When one is missing, use the fallback in its SKILL.md and say which fallback you used.
- Decisions: `docs/adr/`. Domain language: `CONTEXT.md`.
```

Replace the values with what step 2 produced. Drop a line instead of inventing a value.

Done when the block exists and every command in it matches something you read in step 1.

## 4. Verify

- Run each command in the block once. A wrong test command in `AGENTS.md` is worse than none.
- Read the file back and check the block is a single section, not two half-written ones from a previous run.
- If the repo has `scripts/validate.mjs` in this skills repo, run it when a skill changes.

Done when each command ran, or the block says the command is unknown.

## 5. Report

Name the file you wrote, the decisions taken, the commands you could not verify, and the tools that will fall back. Keep it to five lines.
