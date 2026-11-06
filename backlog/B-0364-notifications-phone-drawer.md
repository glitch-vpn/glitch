# B-0364: Open the notification centre in a drawer on the phone

Domain: app-ui, design
Kind: decision
Weight: gets in the way
Found: 2026-11-06, the person
Related: B-0072

## Card
Goal: Open the notification centre as a right-side drawer on every shell, including the phone, as requested on 2026-11-06. Fit the drawer to narrow screens, keep read-on-close and dismissal behaviour, and update K30, flow U and phone frames first. Do not change other panels.
Out of scope: unrelated fixes.
Domains: app-ui, design.
Contract: existing APIs.
Design: existing K16 and rule frames, or K30 and flow U as applicable; the person's requested change updates the pages before Dart.
Copy: existing labels; copy review owns changes.
Flows: determine using tool/areas.dart.
Done when: design and code agree, relevant tests and analyze pass, changed goldens are viewed, and the staged diff passes style review.
Base: oss at 90ca1e30.

## Verified, 2026-11-06
The complete suite passed: 3828 tests, one skipped. Flutter analysis and the areas check passed. Changed screenshots were opened in both themes. On d3c7fce1, the new subscription imported nine servers and connected; notification drawer opened and closed; each launcher identity had one enabled entry, launched the app, and Easy Cam persisted after a cold restart. The original Glitch identity was restored.
