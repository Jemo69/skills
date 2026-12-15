---
name: grill
description: "Interview the user until a plan is unambiguous: one question at a time, each with a recommended answer, exploring the codebase instead of asking what it already answers. Use when the user says grill me, or before starting a change whose goal, scope, data shape, or tradeoffs are still open."
---

# Grill

Reach shared understanding before code exists. The cheapest place to fix a wrong assumption is here, in words, not later in a diff.

## Rules

- **One question per message.** A list of eight questions gets one skimmed answer, not eight.
- **Ship a recommended answer with every question**, and the reason. The user can then say "yes" instead of composing.
- **Explore before asking.** If the codebase, tests, docs, `CONTEXT.md`, an ADR, or `git log` answers it, go read that and report what you found. Only ask what no artifact can settle.
- **Depth first.** Resolve a branch's dependencies before moving sideways. A question about error handling is wasted if the data shape is still open.
- **Prefer a reversible experiment** over a question when running something would settle it. Prototype it, then show the result.
- **Skip taste.** Do not ask about naming, formatting, or library choice when a sensible default exists. State the default and move on.
- **No coding during a grill.** A patch is not an answer to an open question.

Question order that usually works: what outcome, what constraint, what the data looks like, who calls whom, how it fails, what is explicitly out of scope.

## Steps

1. **Read what exists.** Code, tests, docs, history, the last attempt at this. Done when you can name what is already decided and by what evidence.
2. **Write the decision tree.** Three to eight branches in a scratch note. Each branch is either a question or a default you will state. Done when every branch is one or the other.
3. **Ask, one at a time**, in dependency order. After each answer, update the tree: answered, defaulted, or newly opened. Done when no branch is open.
4. **Play it back.** One short summary: the goal, the constraints, the shape, the failure behavior, what is out of scope. Done when the user confirms it or corrects a line.
5. **Record it where the project keeps decisions** — `CONTEXT.md`, an ADR, the issue, or the PR body. Done when a later agent can read the decision without this thread.

If the user stops answering, stop asking. Write the open branches into the record as open, with your recommended answer for each, and proceed on the defaults for anything reversible.

## Decision record

Keep it under fifteen lines:

```md
## Decision: <what was decided>

- Goal: <one sentence, the user's words where possible>
- Constraint: <budget, deadline, compatibility, platform>
- Chosen: <the option>
- Rejected: <the option> — <why>
- Out of scope: <what you will not touch>
- Open: <question>, recommended <answer>
```
