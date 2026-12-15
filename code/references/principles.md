# Principle cards

Short rules behind `code`. Each card names when it applies, so you can read only the one in play. Adapted from pstack's principle skills (Lauren Tan, MIT); the wording is mine.

## Subtract before you add

Applies when sequencing an addition, refactor, or rewrite. Remove dead code, a validator nothing can fail, a stub, an unused export, a compatibility shim for a caller that no longer exists. Then build on the smaller base.

Leave the design simpler and more capable behind the same surface. Cut before you polish.

## Fix the root cause

Applies when debugging. Follow each symptom back to the first place the system went wrong and fix it there. A guard is a fix only when the state it handles is legitimate. Two fixes that share a premise, both failing the same gate, mean the premise is wrong: write it down and test it directly.

## Prove it works

Applies before you declare anything done. Verify against the real artifact: run the feature, read the rendered page, call the endpoint, open the file. Compiling, passing mocks, and a green type check are proxies. `dogfood` is the full loop.

## Type discipline

Applies when designing types or reviewing a signature in any typed language. Make illegal states unrepresentable. Parse at the boundary and pass parsed values. Don't pair a nullable field with a boolean that says whether the null means something. Derive types; don't duplicate them.

## Verifiable units

Applies to multi-step work: sweeps, migrations, runs of similar edits, and how you stack commits and PRs. Break the work into units that each end in a check. Verify each unit before starting the next. Order delivery so the sequence proves itself.

## Explain the number

Applies before you measure and before you trust or report a measurement. Name what limits the number, rule out that it measured something else, and state the spread and the sample count. A single faster run is not a result. See `hill-climb` for the race and `hunt` for the perf paragraph.
