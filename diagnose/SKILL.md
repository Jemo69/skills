---
name: diagnose
description: "Diagnose a hard bug or a performance regression with a disciplined loop: build a fast deterministic repro, minimise, rank falsifiable hypotheses, instrument one variable, fix at a correct seam. Use when the user says diagnose or debug this, reports a bug that will not reproduce, or describes a regression."
---

# Diagnose

A discipline for hard bugs. Skip a phase only when you can say why.

## 1. Build a feedback loop

This is the skill. Everything else is mechanical. With a fast, deterministic, agent-runnable pass/fail signal, you will find the cause. Without one, staring at code will not save you. Spend disproportionate effort here, and refuse to give up.

Ways to build one, roughly in order:

1. A failing test at whatever seam reaches the bug: unit, integration, e2e.
2. A curl or HTTP script against a running dev server.
3. A CLI invocation with a fixture, diffing stdout against a known-good snapshot.
4. A headless browser script (`mishpat`) that drives the UI and asserts on DOM, console, or network.
5. A replay: capture a real request, payload, or event log, and run it through the path in isolation.
6. A throwaway harness with one service and mocked deps, reaching the bug in a single call.
7. A property or fuzz loop when the output is "sometimes wrong".
8. A bisection harness, so `git bisect run` can boot a state and check it.
9. A differential loop: same input through old and new, then diff.

Then improve the loop itself. Is it faster? Is the signal sharper, asserting on the symptom rather than "it didn't crash"? Is it deterministic, with pinned time, seeded RNG, isolated filesystem, and frozen network? A 30-second flaky loop is barely better than none. A 2-second deterministic one is a superpower.

For a non-deterministic bug, the goal is a higher reproduction rate, not a clean repro. Loop it 100 times in parallel, add stress, narrow the timing window. A 50% flake is debuggable; 1% is not.

Done when the loop produces the failure on demand, or you have explicitly stopped and asked for access, an artifact (HAR, log dump, core dump, timed recording), or permission to instrument production. Do not enter phase 2 without a loop.

## 2. Reproduce

Run it. Watch the bug appear.

- [ ] The failure is the one the user described, not a nearby one.
- [ ] It repeats across runs, or at a rate you can debug against.
- [ ] The exact symptom is captured: the error, the wrong output, the timing.

Wrong bug means wrong fix. Done when you have the captured symptom.

## 3. Hypothesise

Write three to five ranked hypotheses before testing any. A single hypothesis anchors on the first plausible idea.

Each must be falsifiable: "If X is the cause, then changing Y makes the bug disappear, and changing Z makes it worse." No prediction means it is a vibe; discard or sharpen it.

Show the ranking to the user. Domain knowledge re-ranks it instantly ("we just deployed #3"). Do not block on the answer.

Done when each hypothesis names its prediction and the probe that would distinguish it.

## 4. Instrument

Every probe maps to one prediction. Change one variable at a time.

Prefer a debugger or REPL over logs. If you log, log at the boundary that distinguishes hypotheses, never "log everything and grep". Tag each line with a unique prefix such as `[DEBUG-a4f2]`, so cleanup is one grep.

For a performance regression, logs are wrong. Establish a timing baseline or profiler reading, then bisect. Measure first, fix second.

Done when one hypothesis survives its prediction.

## 5. Fix with a regression test

A regression test is worth writing only at a correct seam: one that exercises the real bug pattern as it occurs at the call site. A shallow seam, or a unit test that cannot reproduce the chain that triggered the bug, gives false confidence.

If no correct seam exists, that is itself a finding: the architecture prevents locking the bug down. Note it and raise it after the fix.

At a correct seam: turn the minimised repro into a failing test, watch it fail, fix, watch it pass, then re-run the phase 1 loop against the original un-minimised scenario.

Done when the original repro no longer reproduces.

## 6. Clean up and learn

- [ ] Original repro gone, re-checked on the phase 1 loop.
- [ ] Regression test passes, or the missing seam is written down.
- [ ] Every `[DEBUG-...]` line removed; grep the prefix.
- [ ] Throwaway prototypes deleted or moved somewhere clearly temporary.
- [ ] The commit or PR body names the hypothesis that turned out right.

Then ask what would have prevented the bug. If the answer is architectural, hand it to `code` with the specifics. Make that recommendation after the fix, when you know more than you did at the start.
