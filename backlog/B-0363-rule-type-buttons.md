# B-0363: Choose a rule type with wrapping buttons

Domain: app-ui, design
Kind: decision
Weight: gets in the way
Found: 2026-11-06, the person
Related: B-0072

## Card
Goal: Replace the Type dropdown in add and edit rule forms, including the desktop input row, with single-select wrapping tag buttons. Keep all available types visible in roughly two or three rows where space allows, preserve validation and value handling, and update the upstream routing frames first. Reuse the existing button and token system; cover keyboard selection and narrow widths in all six locales.
Out of scope: unrelated fixes.
Domains: app-ui, design.
Contract: existing APIs.
Design: existing K16 and rule frames, or K30 and flow U as applicable; the person's requested change updates the pages before Dart.
Copy: existing labels; copy review owns changes.
Flows: determine using tool/areas.dart.
Done when: design and code agree, relevant tests and analyze pass, changed goldens are viewed, and the staged diff passes style review.
Base: oss at ff5065e4.

## Verified, 2026-11-06
The complete suite passed: 3828 tests, one skipped. Flutter analysis and the areas check passed. Changed screenshots were opened in both themes. On d3c7fce1, the new subscription imported nine servers and connected; notification drawer opened and closed; each launcher identity had one enabled entry, launched the app, and Easy Cam persisted after a cold restart. The original Glitch identity was restored.
