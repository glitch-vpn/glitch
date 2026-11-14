# B-0433: Deleting several selected rules says «Rule removed»

Domain: copy, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, the M9 Windows walk (B-0401), `lib/i18n/en.i18n.json:570`
Related: none

## What happens

Settings › Routing on the desktop: select two rules, Delete. The toast reads «Rule removed», in the
singular, with Undo.

## What should happen

The toast counts what it removed: one rule in the singular, several with their number, in each locale's
plural forms.

## How to see it

Windows, advanced shell, a user group with two rules or more: tick two, press Delete in the «2 selected»
bar.

## Evidence

The walk's report; the key is `settings.routing…removed` at `lib/i18n/en.i18n.json:570`.

## Notes

A plural slang key, written by the copywriter in six locales.
