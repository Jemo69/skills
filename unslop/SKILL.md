---
name: unslop
description: "Cut AI tells from prose: dash connectors, rule-of-three padding, hedge stacking, metaphor nouns, chatbot openers, restated bold labels. Use when the user says unslop, asks to make text sound human, or before publishing a PR body, issue, doc, or article."
---

# Unslop

Edit text to remove the patterns that mark it as machine-written. Scan for the patterns below, then rewrite. Preserve meaning and match the intended tone. Removing tells is not having a different view.

Rule numbers are stable ids that other skills cite. A removed rule leaves a gap.

## Scope

Applies to prose a reader outside this repo will see: PR bodies, issues, docs, commit messages, replies, articles. It does not apply to the reference text inside these skill files, where a dash is a typographic device.

## Rules

3. No trailing "-ing" phrases that add no fact ("highlighting...", "ensuring...").
5. No vague attributions ("experts believe"). Name the source or delete.
7. No AI vocabulary: additionally, crucial, delve, enhance, foster, landscape, pivotal, showcase, testament, underscore, vibrant.
8. Say "is" or "has", not "serves as", "stands as", "boasts", "features".
9. No "not just X, but Y". State the point.
10. Don't force ideas into threes.
11. One name per thing. Repeat it.
12. No "from X to Y" unless X and Y sit on a real scale.
13. No em dashes, en dashes, or hyphens used as dashes, and no parentheses in their place. Use a period or a comma.
14. A colon goes before a list or an example, never mid-sentence as a connector.
15. Don't bold every proper noun or acronym.
16. No bold label and colon that restates its line ("**Performance:** Performance improved..."). A bold lead-in that ends in a period and adds new detail is fine.
17. Sentence case headings.
18. No decorative emojis.
19. Straight quotes.
20. No chatbot phrases ("I hope this helps!", "Let me know if...").
22. No praise or agreement openers. Respond directly.
23. Cut filler. "In order to" becomes "to". Delete "it is important to note that".
24. One hedge at most: "may".
25. No generic conclusions. State specific plans or facts.
26. No abstract metaphor nouns: substrate, wedge, vector, nexus, primitive, harness, surface, scaffolding, paradigm, ratchet, north star, flywheel. Use the concrete word.
27. Say what it does, not how it feels. Name the mechanism or the number. Cut a sentence that could appear unchanged in another project's docs.
28. One idea per sentence. Split a sentence the reader has to reread.
29. Active voice. Name the actor unless it is unknown or doesn't matter.
30. Cut adverbs or use a stronger verb. Give the number.
31. Use the plain word: "use", not "utilize" or "leverage".
32. No metaphor, aphorism, personified code, or figurative verb where a literal phrase exists.
33. Write whole sentences with their articles and verbs. Spell out arrows and abbreviations.

Additions, numbered after the source list:

34. Cut the warm-up. Start at the point.
35. Add nothing. No new claim, example, compliment, or closing offer that the source did not make.

## Steps

**Name the reader and the register.** A PR body for a maintainer, a doc for a newcomer, and a blog post for peers do not take the same voice. Done when you can say both in one line.

**Mark, don't rewrite yet.** Read once and mark every rule hit. Done when you know which paragraphs are actually slop and which are just long.

**Rewrite at sentence level.** Keep the structure unless the structure is the problem. Done when a second scan finds no hits.

**Read it back for meaning.** Compare claims, numbers, and names against the source text. Done when no fact, hedge, or opinion changed except the ones the rules require.

**Report what you changed** in one line per category, or nothing if the user asked only for the text.

## Example

Before:

> This PR isn't just a fix — it's a crucial step toward a more robust, seamless onboarding landscape. Additionally, it ensures that users can complete setup without friction, showcasing the team's commitment to excellence. Let me know if you'd like any changes!

After:

> Onboarding failed when the workspace slug was empty; the form validated only on blur. This validates on submit and keeps the error on the field.

Same claims, no tells, and the reader learns what broke.
