---
name: deslopify
description: "Deslop web, mobile, and backend apps: shrink over-built features to their smallest working shape, strip speculative scaffolding, dead controls, blocking modals, and useless tests. Use when the user asks to deslopify, destuffify, simplify an over-engineered feature, clean up AI slop, or productionize a prototype. Preserves every feature the user asked for; removal is a separate decision the user makes."
---

# Deslop: Shrinking AI-Bloated Apps

A skill to turn bloated, AI-generated prototypes into confident production applications across any language and framework. It removes speculative scaffolding, dead controls, and visual noise, and rebuilds each real feature at the smallest size that still does the job, leaving code easier to read, test, and maintain.

**Core Law**: AI assistants build a 10-line feature as 50 lines of scaffolding. Deslop rebuilds it at 10. The feature survives; the scaffolding does not.

## Feature Preservation

The features in the app are inventory, not candidates. Deslop changes how a feature is built, never whether it exists.

- Every capability present before the work is present after it. Fewer controls, same outcomes.
- When the smallest correct shape still needs the capability, keep the capability and shrink the code around it.
- When a feature looks unused, broken, or fabricated, report it in the ledger. The user decides to remove it. If nobody decided, leave it working.
- Only files and lines on the ledger change. Untouched areas stay untouched.

## Leading Words

- **Ten for Fifty**: the size a feature needs, not the size it was built at. Any build that could be 10 lines instead of 50 ships as 10.
- **Scaffolding**: code a feature carries but never uses. Unused props and parameters, generic wrappers with one caller, config flags nothing toggles, speculative abstractions, retry layers over calls that never fail.
- **Dead Wire**: a control, route, or endpoint bound to a dummy handler, placeholder alert, unpersisted local state, broken link, or swallowed backend error.
- **Fake Canvas**: a cluster of micro-sliders (coordinates, padding, radii, zoom) and drag math stuffed into what should be a responsive component.
- **Blocking Tax**: a modal, alert dialog, or blocking spinner on a high-frequency workflow (creation, quick-edit, scanning, bulk entry).
- **Progressive Disclosure**: the 80% task is clean on first load; deep power tools sit in collapsed, titled panels with live summary badges.
- **Feature Parity**: the app does everything the starting version did, through fewer controls. Verified by walking the same paths, not asserted.
- **Verification Gate**: every shrink passes static analysis, the test suite, and a production build.

## The 6-Phase Execution Sequence

### Phase 1: Reconnaissance & Inventory
Divide the application into 3 to 6 domains (Shell & Navigation, Primary Workflows, Ingestion & Inputs, Detail & Dashboard Views, Settings & Integrations).

For each domain, list the capabilities a user relies on, then hunt the build cost around them:
1. Competing navigation items and button clusters that duplicate one destination.
2. Fake canvas sliders and raw drag coordinate math.
3. High-frequency workflows interrupted by blocking modals.
4. Code paths that serve a hypothetical case no user reaches, and code paths that serve nothing at all.
5. Duplicated helpers, inline magic numbers, and copy-pasted status maps that should be one definition.

**Completion Criterion**: A ledger with one row per target: file and line range, capability at risk, the slop identified, and the smallest shape that keeps the capability. Rows that propose removing a capability are marked `ask`, not executed.

### Phase 2: The Dead Wire Hunt
1. Dummy click handlers, placeholder alerts, and inputs that write local state and never reach the backend.
2. Dead navigation links: placeholder anchors, unrouted paths, mismatched slugs.
3. Silent mutation failures: calls that swallow errors with no user-facing status.
4. State conflicts: toggles that clobber each other or reset when views change.

**Completion Criterion**: Every dead wire is connected to live persistence, or listed as `ask` with the capability it would have served. A control the user asked for gets wired, not deleted.

### Phase 3: Compression, Not Amputation
Rebuild each ledger row at its smallest working shape:
1. **One entry per destination**: keep the destinations, collapse the duplicate triggers. A single primary action with an internal type selector replaces a button row; every type is still launchable.
2. **One smart input**: replace "search by ID / email / phone" tabs with a single field that detects the input type. All query paths survive; the guessing goes.
3. **Drop the Blocking Tax**: replace blocking modals and alerts on fast actions with a 1.0–1.5s toast or an optimistic inline update. Same confirmation, no wall.
4. **Deterministic layout over drag math**: replace coordinate sliders and manual placement with presets and responsive layout. Same arrangement control, no clipping.
5. **Collapse speculative code**: inline single-caller wrappers, drop flags nothing toggles, delete retry and cache layers the call graph never needs, replace custom abstractions with the standard library.
6. **Wire or park AI meta-features**: an evaluator, rewriter, or grader on user input is either wired to a real analysis path the user asked for, or parked in the ledger. Never gate the user's own input behind it.

The test for each row: does the app still do the thing? If yes, take the smaller build. If no, the row becomes `ask`.

Consult [`reference/anti-patterns.md`](reference/anti-patterns.md) for diagnostics. Apply each remedy as a shrink; only a fabricated capability that no flow consumes can be removed without the user.

**Completion Criterion**: Every capability from Phase 1 still reachable, each through fewer controls and less code. No row removed without a user decision.

### Phase 4: Progressive Disclosure
Where the app needs real depth (visual builders, advanced filters, theme engines, export pipelines):
1. **Tier 1**: the primary outcome takes under 15 seconds and opens no configuration panel.
2. **Tier 2 & 3**: deep controls live in collapsed accordions, side sheets, or drawer tabs, collapsed by default.
3. **Live summary badges**: current values show on the collapsed header.
4. **Deterministic layouts**: calculated proportions and responsive systems, not freehand dragging.
5. **Guardrails**: validate customization where it can break (contrast on color overrides, dimension bounds, schema checks).

**Completion Criterion**: Every advanced control from the starting version is still reachable; the default view does not show it.

### Phase 5: Maintainability Where You Touch
Simplify the code the ledger already covers. Leave working structure alone.
1. **Split on contact**: break up a file or class when the current change needs a seam, not to hit a line count. A 400-line file that reads fine and needs no edit stays.
2. **One definition per constant**: extract duplicated magic numbers, status maps, enums, and palettes into a single module when the change touches more than one caller.
3. **Strict types at the boundaries you edit**: explicit types on changed public signatures and props; no new untyped dictionaries or escape hatches.
4. **State as local as it goes**: move state down to the subtree that uses it, in the code you are already changing.
5. **No new abstractions**: reach for the language and platform first.
6. **Dead artifacts in touched files**: unused imports, orphaned helpers, commented-out blocks.
7. **Tautological tests**: delete assertions that cannot fail (`assert True`, `expect(true).toBe(true)`), mock-only wiring checks, and tests of code that no longer exists. Keep and fix tests that assert observable behavior; a failing test means the code changed, not that the test should go.

**Completion Criterion**: Files on the ledger are simpler than they were. Files off the ledger are unchanged. Every surviving test can fail.

### Phase 6: Verification Gate & Commit
1. **Static analysis and types**: zero errors from the project's analyzer, linter, or typechecker.
2. **Test suite**: all tests pass.
3. **Production build**: the release artifact compiles and bundles.
4. **Parity walk**: exercise each capability from Phase 1 in the built app. Record the path and the result.
5. **Commit**: name the capabilities preserved and the lines removed.

**Completion Criterion**: Working tree clean, gates green, parity walk recorded, and the diff shows deletions only in scaffolding, duplication, and dead code.
