---
name: code
description: "Write or refactor production code with restraint: the happy path reads as the use case, input is parsed once at the edge, every layer pays rent. Use for feature work, bug fixes, refactors, architecture changes, and simplification."
---

# Code with restraint

Make the normal case the easiest code to read. Every added concept has to pay rent: it hides real mechanics, enforces an invariant, or isolates a proven change boundary.

Read [principles](references/principles.md) when a design call is contested. Read [design sources](references/design-sources.md) when you need the vocabulary or the provenance behind a rule. Routine work needs only the steps below.

## 1. Establish context

- Read the repository instructions and the conventions in nearby files.
- Trace the callsites, data flow, tests, and the user-facing boundary.
- Find the existing behavior and its source of truth before adding a second path.
- Separate observed constraints from imagined requirements.

Done when the current flow, the intended outcome, who owns the data, and the way to verify it are all concrete.

## 2. Choose the smallest honest design

- Extend an existing abstraction when that makes the behavior clearer.
- Start with a direct use-case implementation when the problem is small.
- Extract an interface, service, repository, helper, or value object only when it owns an invariant, hides substantial mechanics, has more than one real implementation, removes stable repetition, or isolates a proven change boundary.
- Count the cost across files, call hops, types, configuration, tests, and concepts.
- Keep security, authorization, data-integrity, concurrency, and compatibility behavior that an existing contract requires.

Patterns are vocabulary for designs that already emerged, not a checklist. A pass-through wrapper, a DTO that mirrors a domain type, an enum plus a boolean that encode one state, or a config key with a single value all cost more than they return.

Done when every added concept names a job larger than its cost.

## 3. Shape the happy path

- Make the top-level function read as the use case.
- Reject invalid input and broken invariants with early guards, then keep the rest flat.
- Keep related code together. Push protocol, process, storage, and platform mechanics behind narrow, intention-revealing interfaces.
- Give mutable state and its invariants one owner.
- Separate decisions from IO when that separation removes complexity, not by reflex.
- Let failures reach the existing user-facing boundary unless recovery is product behavior.

The shape to aim for:

```ts
const version = Version.parse(input)

await server.stop()
await cli.install(version)
await cli.requireVersion(version)
await server.start()
```

Done when a reviewer can follow the normal flow top-down without reconstructing low-level mechanics.

## 4. Parse once at the boundary

- Parse external, persisted, IPC, network, and configuration input once, at the boundary.
- Represent legal states with precise types, tagged unions, schemas, value objects, and required parameters.
- Derive types from the source of truth instead of maintaining a parallel declaration.
- Pass trusted values inward. Use assertions only for conditions the caller must already guarantee.
- Return the value that answers the caller's actual question.

Done when invalid data fails at its first owned boundary and no inner function repeats the same validation.

## 5. Verify stable behavior

- Test the use-case boundary and the observable result, order, or failure.
- Reproduce a bug before fixing it when practical, then keep the smallest test that protects the contract.
- Run focused checks proportional to the change and its risk. Use `dogfood` when the change is user-facing.
- Review the final diff for pass-through layers, speculative branches, stale compatibility code, and helpers that hide nothing.
- Update affected documentation and delete temporary artifacts.

Done when the requested behavior works, focused verification passes, and one more simplification would damage clarity, correctness, or a real boundary.

## Review pass

Before you call it done, read the diff once asking only: what can be deleted, what can move closer to its caller, and what is validated twice?
