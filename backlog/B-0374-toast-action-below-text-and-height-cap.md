# B-0374: A toast's action stands beside the close button, and its text is cut to one line

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build; `lib/core/ui/glitch_toast.dart`
Related: B-0127

## What happens

The action («Undo», «Reconnect») moved from under the toast's text to the right edge, next to ×, and
the toast is one fixed line of 48 on the phone. A long message is cut at the line's end with «…», so a
failure that needs its words (which engine carries which protocols, for one) is not readable.

## What should happen

On the phone the action is under the text, as it was, and the text wraps in full up to a ceiling; past
it the text ends with «…». The ceiling is about 20–25 % of the screen's height, which on d3c7fce1 (791 dp
high) is roughly 160–200 dp, and the character count is worked out from the height a toast really takes,
not guessed. A toast with a short message stays as low as it is now. The desktop is not changed by this
word; the person spoke of the phone.

## How to see it

Phone: remove a rule (Undo), or trigger a failure with a long message such as `noEngineCarriesGroup`.

## Evidence

- `d9b09046` and `b68bc3b9` (2026-11-05) drew F8's toast on one line with the action and the dense × at
  the right; `3d90b9ad` (2026-10-21) had the action under the text. `docs/map/design.md` makes the pages
  the drawing, and the pages' F8 now says «one line» and «at the right the action … and after it the ×»,
  so this goes back to design first.
- `GlitchToast`: the message is `Text(maxLines: 1, softWrap: false, overflow: ellipsis)` in a
  `SizedBox(height: metrics.toast - 2 * scale)`.
- Up to three toasts stack (`GlitchToast.stackDepth`), the older ones peeking below by 11.

## Notes

Design owns the height rule and the stack's behaviour with a tall toast. Whether the cap is a fraction
of `MediaQuery` height or a line count is for the pages to say; a line count is easier to test, and at
`label` 14/20 a fifth of 791 dp is about seven lines with the action row.

## Decided, 2026-11-11

By the coordinator: a toast without an action stays 48 tall; one with an action takes its action under the text (86 at one line).
