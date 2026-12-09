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

## Done

582ee09d, 5fc20135, d76c47ba. On the desktop and the TV a toast wraps from 328 up to 512 (420 on the TV)
and up to six lines, one line 40 and 20 for each further one; on the TV every toast stands at the foot of
the safe area, one at a time, a toast with no action has no × and waits behind one with an action, and
Back closes only a toast with an action; the desktop's and the TV's timeout grows by 2 s a line. Goldens
US6, TV109 and TV112. Walked on the stick in Russian: K16's toast on two whole lines at the foot, focused,
no × and no timer, Back closes it; a no-action toast leaves by itself and Back goes to the screen. On
Windows the toasts stand whole with their × and action centred. Not seen live: a toast of three lines or
more (none is that long) and the waiting toast (the stick cannot raise one behind an action toast). The
whole suite passed at the merge.

## Cost

Two design runs, one builder run, two fix runs, two style reviews, one domain review and one walk.
