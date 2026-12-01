# B-0608: A toast's text is cut on one line on the TV and the desktop

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-01, the person, on the TV in Russian
Related: B-0469

## What happens

On the desktop's scope, which the TV shares, an F8 toast is one line of 40 that hugs its text from
`GlitchToast.minWidth` up to `maxWidth` 380 and then ends in «…» (`lib/core/ui/glitch_toast.dart`). A
toast with a title alone loses its end in Russian, whose words run longer than the English the width
was set against. The phone wraps up to six lines and is not cut.

## What should happen

A toast's text reads whole in every locale on the TV and the desktop.

## How to see it

The TV in Russian: any toast with a title alone longer than the width, such as a routing write's (K16).
The same text on the Windows app.

## Notes

Design first: F8 says the desktop's toast is one line. Whether it wraps to a second line, grows wider, or
the TV keeps its own rule is the designer's to draw in four themes, with the longest Russian and German
toasts the app has.

## Decision

The person approved the drawn toast on 2026-12-01 (q50, «Да, так»): on the desktop and the TV the title wraps up to
six lines instead of ending in «…», the toast hugging its text from 328 to 512 on the desktop and to 420 on the TV;
a TV toast with no action has no × and stands at the foot of the safe area, where a toast with an action stands; and
on the desktop and the TV a toast stays 2 s longer for every line after the first, while the phone keeps 3 s and 5 s.
Flow U step 5, US3–US7, TV109–TV113 and F8.
