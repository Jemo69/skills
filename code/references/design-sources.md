# Design sources

Vocabulary and provenance for the rules in [`../SKILL.md`](../SKILL.md). Read only as far as the current design question needs.

Distilled from Akshar Patel's `code-with-restraint` (MIT), which credits Hona's [`code-like-luke`](https://gist.github.com/Hona/53142c07c9decb735392f132ace34003) gist.

## Vocabulary

| You want to | The word |
|---|---|
| Keep the main function readable | Composed Method, use-case orchestration, intention-revealing interface |
| Coordinate named operations | Application Service, Use Case Interactor, Transaction Script |
| Hide substantial mechanics | Information hiding, deep modules, complexity pulled downward |
| Separate decisions from process and network work | Functional Core and Imperative Shell, Ports and Adapters |
| Organize around user behavior | Vertical Slice Architecture, Screaming Architecture |
| Encode invariants in types | Type-driven design, illegal states unrepresentable |
| Turn boundary input into trusted values | Parse, Don't Validate; smart constructor; refinement type |
| Enforce caller and object guarantees | Design by Contract, preconditions, postconditions, invariants |
| Keep the valid path flat | Guard clauses, fail-fast design |
| Avoid imagined requirements | YAGNI, evolutionary design, speculative generality |
| Extract reuse after evidence | Rule of Three, semantic compression, AHA programming |
| Give state and behavior one owner | Encapsulation, Tell Don't Ask, Information Expert |
| Judge the navigation cost of an abstraction | Locality of Behaviour |

## Start here

1. John Ousterhout, [A Philosophy of Software Design](https://web.stanford.edu/~ouster/cgi-bin/book.php): deep modules, complexity as the enemy.
2. Alexis King, [Parse, Don't Validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/): trusted boundary values.
3. Scott Wlaschin, [Making Illegal States Unrepresentable](https://fsharpforfunandprofit.com/posts/designing-with-types-making-illegal-states-unrepresentable/).
4. Gary Bernhardt, [Functional Core, Imperative Shell](https://www.destroyallsoftware.com/screencasts/catalog/functional-core-imperative-shell).
5. Martin Fowler, [YAGNI](https://martinfowler.com/bliki/Yagni.html): the full cost of speculative capability.
6. Jimmy Bogard, [Vertical Slice Architecture](https://www.jimmybogard.com/vertical-slice-architecture/).
7. Alistair Cockburn, [Hexagonal Architecture](https://alistair.cockburn.us/hexagonal-architecture/).
8. Carson Gross, [Locality of Behaviour](https://htmx.org/essays/locality-of-behaviour/).
9. Carson Gross, [The Grug Brained Developer](https://grugbrain.dev/): delay abstractions until stable cut points appear.
10. Sandi Metz, [The Wrong Abstraction](https://sandimetz.com/blog/2016/1/20/the-wrong-abstraction): prefer removable duplication to rigid reuse.

For the argument against small-method decomposition, read [Ousterhout versus Clean Code](https://github.com/johnousterhout/aposd-vs-clean-code).
