# B-0365: Review the wording of the completed settings flows

Domain: copy
Kind: decision
Weight: gets in the way
Found: 2026-11-06, the person
Related: B-0072

## Card
Goal: Review the English and Russian source strings changed since 17cce4e9, with the current settings, routing and notification screens as context. The person delegates wording approval. Remove redundant explanatory copy and use standard settings terms. Apply any corrections to all six locales, regenerate slang, and test translation parity. Do not change product behaviour.
Out of scope: unrelated fixes.
Domains: copy.
Contract: existing APIs.
Design: existing K16 and rule frames, or K30 and flow U as applicable; the person's requested change updates the pages before Dart.
Copy: existing labels; copy review owns changes.
Flows: determine using tool/areas.dart.
Done when: design and code agree, relevant tests and analyze pass, changed goldens are viewed, and the staged diff passes style review.
Base: oss at ff5065e4.

## Verified, 2026-11-06
The complete suite passed: 3828 tests, one skipped. Flutter analysis and the areas check passed. Changed screenshots were opened in both themes. On d3c7fce1, the new subscription imported nine servers and connected; notification drawer opened and closed; each launcher identity had one enabled entry, launched the app, and Easy Cam persisted after a cold restart. The original Glitch identity was restored.

## Done, 2026-11-11

The review of the copy that accumulated since 2026-11-05 (c2f19da7..2a38a7eb), against `docs/map/copy.md`, *How a translation reads*.
