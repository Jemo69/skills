---
name: hunt
description: "Find and verify unreported, unclaimed bugs and worthwhile performance wins in a repository, with a reproduced baseline and a proven fix, and file nothing. Use for issue hunting, contribution discovery, or before proposing an open-source fix."
---

# Hunt

Find problems worth fixing, not reasons to make changes. A finding survives only with a real affected workflow, a reproduction on the current baseline, no public duplicate or active owner, and a demonstrated improvement.

Ordinary use changes nothing and files nothing. Experimental patches go in an isolated checkout. When the user asks to publish, hand the verified findings to `file-pr`.

## 1. Establish the target

- Resolve the repository, the canonical upstream, the intended base branch, the supported environment, and the scope. Read the contribution guide and the repository instructions.
- Inspect current upstream code and recent commits. Record the baseline commit and installed versions. Never diagnose a shipped capability from a stale checkout.
- Map the user paths, state transitions, failure boundaries, and hot paths. Prefer correctness, usability, reliability, and resource cost over style and speculative compatibility.

Done when the target, baseline, realistic workflows, and verification commands are explicit. If access is missing, name that exact blocker.

## 2. Check who already knows or owns it

For each candidate, use the host's live search, not local history. Search the canonical repo's open and closed issues and PRs, including drafts, rejected proposals, relevant merged fixes, comments, and linked work. Include discussions or a roadmap when the project uses them to claim work.

Search by symptom and user-facing behavior as well as by symbol. Read plausible matches. Check assignments, claims in comments, linked branches, recent fixes, and active PRs. An unassigned issue can still have an owner. A closed report is still a report.

Record the search time, the queries, and the links. Hold the candidate when the check is unavailable or inconclusive; never call it unclaimed.

Done when the evidence supports "no public report or active work found in the checked sources as of <time>". Private work cannot be ruled out, so never claim it.

## 3. Prove the problem matters

Trace the cause through current code. Reproduce the behavior on the recorded baseline, in a supported workflow, and separate a project defect from local configuration, a missing dependency, unsupported use, stale tooling, or a warning the tooling emits on purpose.

Show who hits it, under what normal conditions, and what it costs. A contrived input or a theoretical race alone is not a finding.

For performance, measure before proposing. Use comparable builds, inputs, hardware, settings, and cache state. Run warmup, repeat trials, report the spread and sample count, and separate the effect from noise. Relate the gain to how often the path runs. A smaller line count or one faster run is not a result. See `hill-climb` for racing approaches.

Done when a reproducible baseline and concrete user impact are documented. Drop what you cannot substantiate and report blocked leads separately.

## 4. Prove the smallest improvement

Read `code` before writing the patch. Keep it on the demonstrated cause, the existing abstractions, and required contracts.

In the isolated checkout, apply the smallest fix that shows the improvement. Run the same reproduction on baseline and patch. Protect the behavior with a focused regression test where a correct seam exists. Check adjacent failures and update affected documentation. For optimizations, preserve observable behavior and report cost shifted to memory, startup, or allocations.

Build the comparison the result deserves: matching screenshots, a short video for motion, a benchmark table, or exact input and output. `mishpat` and `boaz` capture the run; `slop-media` publishes it. Compare the same scenario and settings, inspect the artifact, and keep private data out of it.

Done when baseline shows the problem, the patch shows a useful correction, checks pass, and the comparison supports the claim. Without that, the candidate is not a finding.

## 5. Report the verified findings

For each retained finding:

- The affected workflow, impact, baseline commit and environment, and source locations.
- Reproduction steps or benchmark commands, with the observed baseline result.
- The focused fix, regression checks, before/after evidence, and measured limits.
- The duplicate and ownership search: time, queries, links, residual uncertainty.
- The patch location and the next concrete action.

Summarize what you covered and what you did not. Zero verified findings is a valid result. Do not turn suspicion into an issue, do not infer the project is clean, and do not keep searching to fill a quota.
